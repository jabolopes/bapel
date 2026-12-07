# Bapel Memory Model: Developer-Defined Regions & Path-Dependent Pointers

## 1. Core Idea

Bapel's memory model is based on **developer-defined regions**:
* **Only specific regions** allow dynamic allocation (normal values and structs are not allocators).
* **A region represents both memory ownership and an allocator.** Objects allocated from a region share that region's lifetime and are destroyed when the region is destroyed.
* **Inline values vs. region pointers:** Plain data lives inline by value; references to region-allocated objects are **path-dependent pointer types** (`r.Ptr<T>`).
* **No borrow checker, no GC, no per-object ref-counting.** Memory safety across lifetimes is enforced statically via a **region subtyping lattice** and **path-dependent pointer types**.

* **A region is a separate construct from domain objects:** A region strictly owns memory and provides an allocator; domain objects (`Config`, `Cache`, `Request`) are plain structs allocated *inside* a region.

---

## 2. Regions as Ownership + Allocator (Process State vs. Request State)

Separating **region lifecycle** (creation and destruction of a scope) from **container resizing** (growing/shrinking a cache or map) lets a single abstraction cover both short-lived request state and long-lived process state:

| Region | Lifetime | Allocator Strategy | Example Usage |
| :--- | :--- | :--- | :--- |
| **`App`** | Entire process | **Dynamic allocator** (supports `alloc` + `free`) | Application-wide state, `Cache`, connection registries |
| **`Rpc : App`** | Single request handler | **Arena / bump allocator** (bulk-freed on exit) | Parsed requests, intermediate buffers, responses |
| **Stack block** | Lexical `{ ... }` scope | **0-capacity allocator** (or reserved stack buffer) | Local variables (`&x`), zero-heap scratch buffers |

* A `Cache` living in `App` is owned by `App` and destroyed when `App` exits.
* Because `App`'s allocator supports dynamic allocation and deallocation, `Cache` can freely resize up or down and reclaim evicted entries immediately—without waiting for process shutdown.
* Because `Cache` can evict and free entries while `App` is still alive, it follows the container safety invariant in [Section 6](#6-container-invalidation-as-a-library-invariant): rather than handing out raw `app.Ptr<User>` pointers into evictable slots, `Cache::get` copies the value into the caller's region (`rpc.Ptr<User>`).
* **Out-of-Memory (OOM) Behavior (Sticky `region.oom` + Unset Pointers):** When a region's allocator cannot satisfy an allocation (e.g., a 0-capacity stack block or a bounded `Rpc` arena):
  * The region sets a **sticky `oom = true` flag**, causing all subsequent allocations (and async I/O operations allocating from that region) to short-circuit and fail immediately.
  * `r.alloc<T>(...)` returns an **unset** pointer (`!p.is_set()`), which callers can check explicitly or propagate with `?` (no exceptions, `-fno-exceptions` friendly).
  * Containers (`StringBuilder::append`, `Vector::push`) can set `oom = true` and no-op without forcing `?` on every mutation; the RPC handler checks `if (rpc.is_oom())` before sending a response, guaranteeing it never sends a half-built response or crashes the server.
* In C++20, this maps directly to `std::pmr::memory_resource` (e.g., `std::pmr::synchronized_pool_resource` or default heap for `App`, and `std::pmr::monotonic_buffer_resource` for `Rpc`).

---

## 3. Inline Values vs. Path-Dependent Region Pointers

Bapel keeps **inline values** and **region pointers** strictly separate:

1. **Inline Values (`T`):** Stored directly inside the enclosing object or stack frame (e.g., `i32`, `Point`, `String`). If an inline value owns dynamic memory (like `String`'s buffer), it allocates from its enclosing region's allocator.
2. **Path-Dependent Region Pointers (`r.Ptr<T>` and `r.MutPtr<T>`):**
   * `r.Ptr<T>` is a **read-only** pointer (`const T*` in C++20) to a `T` owned by region instance `r`.
   * `r.MutPtr<T>` is a **mutable** pointer (`T*` in C++20) to a `T` owned by region instance `r`.
   * Pointers start **unset** when default-initialized (enabling trivial zero-initialization and two-phase initialization without mandatory constructors). They cannot be compared to `0`; instead, their state is checked via an explicit method (e.g., `p.is_set()`, lowering to `p != nullptr` in C++20).
3. **Field Projection:** Taking the address of an inline field of an object in region `r` produces a pointer in the **same region `r`** (e.g., if `a` has type `r1.Ptr<Request>` and `path` is an inline `String`, then `&a.path` has type `r1.Ptr<String>`).
4. **Unified Slices (`Slice` / `MutSlice`) & `String`:** Because the region `'r` owns the underlying buffer rather than the string/slice itself, Bapel needs only **one** string type (no `std::string` vs. `std::string_view` split):
   * **`Slice ['r: Region, 't]`** (`{ data: 'r.Ptr 't, len: i64 }` $\rightarrow$ `std::span<const T>` in C++20): read-only, $O(1)$ zero-allocation slicing, **covariant in `'r`**.
   * **`MutSlice ['r: Region, 't]`** (`{ data: 'r.MutPtr 't, len: i64 }` $\rightarrow$ `std::span<T>` in C++20): fixed-length mutable slice, **invariant** in `'r` and `'t`, implicitly downgrades to `Slice 'r 't`, cannot cross thread boundaries, and never resizes/invalidates.
   * **`String ['r: Region]`** (distinct UTF-8 text type wrapping `Slice 'r u8` $\rightarrow$ `std::string_view` in C++20): keeps text separate from raw bytes (`s.as_bytes() -> Slice 'r u8` in $O(1)$), **covariant in `'r`**. String literals have type `String Static` and convert implicitly to `String 'r` with zero copying. (Incremental building uses a `StringBuilder` that freezes into `String 'r`.)

### Why Path-Dependent Types?
If `Ptr<T>` belonged to the *class* `Rpc` (`Rpc::Ptr<T>`), two concurrent requests `rpc1` and `rpc2` would share the same pointer type, allowing `rpc1` to store a dangling pointer to `rpc2`.

With **path-dependent types**, the pointer type depends on the **region instance**:
* `rpc1.Ptr<Request>` and `rpc2.Ptr<Request>` are **distinct, incompatible types** at compile time.
* No separate lifetime syntax (`'a`) is needed—the region variable `rpc1` *is* the lifetime.
* **Path stability:** Soundness requires that region variables (`rpc1`, `rpc2`) cannot be reassigned. Because regions are lexically scoped, region bindings are automatically immutable.
* **Zero runtime cost:** Path-dependent types exist only in Bapel's type checker; in C++20, `r.Ptr<T>` erases to `const T*` and `r.MutPtr<T>` erases to `T*`.

---

## 4. Static Region Subtyping Lattice

Regions form a compile-time **subtyping lattice** ordered by the "outlives" relation (`A <: B` means "`A` lives at least as long as `B`"):

```text
       Static          (program binary / string literals — outlives everything)
         |
        app            (longest dynamic region: outlives both r1 and r2)
       /   \
     r1     r2         (sibling Rpc instances)
       \   /
      r1 ⊔ r2          (alive only while BOTH r1 and r2 are alive)
         |
       frame           (function stack frame — implicit leaf region)
         |
       block           (inner lexical `{ ... }` scope)
```

### Stack Frames as Implicit Leaf Regions
Stack frames are not a special case—every function body and inner `{ ... }` block is simply an implicit leaf `Region` sitting below all in-scope regions in the lattice:
* By default, a stack block's allocator has **0 capacity** (`std::pmr::null_memory_resource()` in C++20), though a block can optionally reserve a fixed-size stack buffer (`std::pmr::monotonic_buffer_resource(buf, N, ...)`).
* Taking `&x` / `&mut x` of a local variable produces `block.Ptr<T>` / `block.MutPtr<T>`.
* The standard outlives rule automatically forbids returning `&x` from a function or storing `&x` into an outer block, `rpc`, or `app`, while still allowing `&x` to be passed downward to any callee expecting `r.Ptr<T>`.

### Subtyping & Variance Rules
* **Covariant read-only pointers (`r.Ptr<T>`):** If `A <: B`, then `A.Ptr<T>` implicitly converts to `B.Ptr<T>` (a longer-lived read-only pointer can always be passed where a shorter-lived one is expected, e.g., `app.Ptr<Config>` $\rightarrow$ `r1.Ptr<Config>`).
* **Invariant mutable pointers (`r.MutPtr<T>`):** `A.MutPtr<T>` is **never** a subtype of `B.MutPtr<T>` even when `A <: B`. This prevents passing a long-lived `app` object where a mutable `rpc` object is expected and overwriting one of its fields with a short-lived `rpc` pointer. *(A `r.MutPtr<T>` does implicitly downgrade to a read-only `r.Ptr<T>`, which can then be passed covariantly to any child region.)*
* **Sibling join (`r1 ⊔ r2`):** Combining `r1.Ptr<T>` and `r2.Ptr<T>` (e.g., in an `if/else`) produces `(r1 ⊔ r2).Ptr<T>`. It can be **read** safely while both `r1` and `r2` are alive, but **cannot be stored** into either `r1` or `r2` (since `r1 ⊔ r2` is shorter than both).
* **Outlives-checked stores:** An object living in region `R` can only store a pointer `S.Ptr<T>` if `S <: R` (`S` outlives `R`).
  * An object in `r1` can store `r1.Ptr<T>` or `app.Ptr<T>`.
  * An object in `app` can **only** store `app.Ptr<T>` (never `r1.Ptr<T>`).

### Accepted Trade-offs (Non-Hierarchical Patterns)
A static region hierarchy does not prevent any program from being written, but it excludes zero-copy direct pointers when lifetimes are non-nested. Bapel accepts these trade-offs:
* **Parent-tracking-children (Registries, Pub/Sub, Active RPC lists):** Use handles/IDs (e.g., `ConnectionId`) rather than direct pointers from `App` to `Rpc`.
* **Evictable long-lived state (Caches):** `Cache` copies values into the active region (`cache.get(key) -> ctx.region.Ptr<User>`, resolving to `rpc.Ptr<User>` inside `region rpc`, or unset on miss) rather than handing out raw pointers into evictable slots.
* **Overlapping sibling lifetimes (Request coalescing):** Hoist shared state to a common ancestor region or copy between regions.

---

## 5. Lexical Region Lifecycle & C++20 Concurrency

Regions are **strictly lexically scoped**:
* A region is created on block entry (`region rpc : app { ... }`) and automatically destroyed on block exit.
* Lexical nesting statically guarantees the region hierarchy (`app <: rpc`) and ensures no `rpc.Ptr<T>` can escape the block.

### C++20 Concurrency & Data-Race Freedom
Bapel targets **C++20** and relies on **structured concurrency**:
* **C++20 Coroutines (`co_await` / `co_return`):** Preserve lexical scoping across suspension points; a `region rpc` block stays alive across `co_await` and is destroyed via RAII when the coroutine completes.
* **OS Threads (`std::jthread`):** Automatically join on scope exit.
* **Lifetime soundness rule:** Any child coroutine or thread using `rpc` must be awaited/joined before the `region rpc` block exits (no detached/fire-and-forget tasks capturing child regions).
* **Data-race freedom (no `MutPtr<T>` across thread boundaries):**
  * Shared parent regions (`App`) can only be passed across concurrent task/thread boundaries via **read-only `Ptr<T>`**—passing `app.MutPtr<T>` to a spawned thread/task is a compile-time error.
  * Shared mutable state in `App` uses **`Mutex<T>`** (or internally-synchronized types like `Cache`, accessed via `app.Ptr<Cache>`). Calling `mutex.lock()` opens a lexical scope providing a mutable view that cannot escape `block`, while stores into `T` are still checked against `T`'s owning region (`app`, i.e., `S <: app`).
  * `App` uses a thread-safe allocator (`std::pmr::synchronized_pool_resource`), while per-request `Rpc` arenas remain fast and lock-free (`std::pmr::monotonic_buffer_resource`).

### Destructors & Region-Scoped `defer`
Arena regions (`Rpc`) do **not** run implicit per-object destructors—memory is bulk-freed in $O(1)$ on region exit. Instead, cleanup of external resources (files, sockets, locks, or custom teardown) is **explicit and opt-in** via **`r.defer(closure)`**, which runs in LIFO order when region `r` exits (not when the current helper function returns):
* **Closure allocation:** `r.defer(closure)` allocates an intrusive `DeferNode` (`{ next, fn_ptr, captured_state }`) directly inside region `r`'s own allocator and pushes it onto `r.defer_head` (returning `false` and setting `r.oom = true` on OOM; shared regions like `App` use an atomic push on `defer_head`, while `Rpc` stays lock-free). On exit, `r` walks `defer_head` in LIFO order and then bulk-frees its memory (including all `DeferNode`s).
* **0-capacity stack blocks:** A `defer` targeting the current lexical stack block requires no dynamic allocation—it lowers directly to a C++20 stack RAII guard (`ScopeExit`).
* **Capture safety:** Because the closure lives in `r`, the standard outlives rule automatically guarantees it can only capture values or pointers from regions `S <: r` (never pointers to a helper function's shorter-lived stack frame).
* **C++ FFI ownership transfer (`r.own(...)`):** Built directly on `r.defer(...)`, `r.own(unique_ptr<T>)` (or `shared_ptr<T>`) transfers ownership of a C++ FFI heap object to region `r` with zero copying, returning a path-dependent `r.MutPtr<T>` (or `r.Ptr<T>`). A `DeferNode` destroys the C++ object when `r` exits; if `r` is OOM when registering the `DeferNode`, the input smart pointer is destroyed immediately (no leak) and `r.own` returns an unset pointer.

---

## 6. Container Invalidation as a Library Invariant

Region lifetimes alone do not prevent a mutable container inside a live region from invalidating pointers to its own elements (e.g., `Vector::push` reallocating its buffer, or `Cache` evicting an entry).

In Bapel, **container invalidation is a library responsibility, not a language-level borrow-checking problem**:
* Safe containers must follow one invariant: **never both hand out raw inner pointers and invalidate them on mutation/eviction** (e.g., `Cache` copies into the caller's region; `Vector` uses value/index access or stable storage).
* This keeps the core language free of a borrow checker.

---

## 7. Ergonomics: `scope ['r: Region](ctx: Context 'r)` & Erased Region Parameters

To avoid manually threading `'r` and `ctx` through every declaration while keeping the type system principled:

* **`scope ['r: Region](ctx: Context 'r) { ... }` (Section Discharge & Capabilities):**
  * Separates the **compile-time region name `'r`** (which indexes pointer types `'r.Ptr T` and erases at runtime) from the **runtime capability `ctx: Context 'r`** (the handle proving `'r` is live and allocatable—following Capability Calculus / Coq `Section` discharge / Scala 3 context functions).
  * Inside `scope ['r: Region](ctx: Context 'r) { ... }`, `'r` and `ctx` are in scope for every `type`, `impl`, and `fn`; `ctx.region.alloc` directly returns `'r.Ptr T`.
  * **Single-region auto-application:** When exactly one `'r: Region` is in scope, referencing a region-parameterized type (`IrType`) without an explicit argument automatically applies `'r` (`IrType 'r`). When multiple regions are in scope, explicit arguments (`IrTerm 'mod`, `ContextNode 'tc`) are required.
  * Read-only blocks (`scope ['r: Region]` without `(ctx: Context 'r)`) omit `Context*` in C++20 entirely.
  * Inside `region rpc : app { ... }`, `ctx` is bound to `Context rpc`; to allocate into a different region, rebind lexically (`with region app { ... }`). Because `ctx` is a normal function parameter (not `thread_local`), it lives safely in the C++20 coroutine frame across `co_await`.
* **Erased region parameters (`<r>` and `_`):** Read-only pointer parameters that don't allocate use compile-time region parameters (`<r1, r2>`) or wildcard `_` (anonymous inferred region), which **erase completely** in C++20.
* **Structs holding regions:** Although `Region` is separate from domain structs, a struct (e.g., `struct App { region: AppRegion, ... }`) can hold a `Region` field; its immutable path `app.region.Ptr<T>` is a valid path-dependent pointer.

---

## 8. Concrete Bapel Sketch & C++20 Lowering

### Bapel

```bapel
region App (allocator = Dynamic);
region Rpc : App (allocator = Arena);

struct Request(app: App, r: Region) {
    id: i32,                      // Inline value
    path: String r,               // Unified immutable slice in region r (std::string_view)
    app_config: app.Ptr<Config>,  // Path-dependent pointer into App
}

struct Cache {
    // Allocates the returned copy into the active region (`ctx.region`), or returns unset on miss.
    fn get(key: String _) -> ctx.region.Ptr<User>;
}

// Read-only helper: `_` erases completely in C++20.
fn log_path(req: _.Ptr<Request(_, _)>) {
    print(req.path);
}

// `r1`, `r2` inferred from `a` and `b`; join yields `String (r1 ⊔ r2)`.
fn pick_path<r1, r2>(a: r1.Ptr<Request(_, r1)>, b: r2.Ptr<Request(_, r2)>, cond: bool)
    -> String (r1 ⊔ r2)
{
    if cond { a.path } else { b.path }
}

async fn handle_rpc(app: App,
                    config: app.Ptr<Config>,
                    cache: app.Ptr<Cache>, // Internally synchronized; read-only pointer across threads
                    raw_path: String _) {
    region rpc : app {
        // `ctx.region` is bound to `rpc` inside this block.
        let req = ctx.region.alloc<Request(app, rpc)>(Request(app, rpc) {
            id: 42,
            path: String::copy(raw_path), // copies bytes into `rpc`
            app_config: config,
        });
        if !req.is_set() { return; }

        let user = await fetch_user(cache, req); // returns rpc.Ptr<User> (check with `user.is_set()`)
        log_path(req);
    } // `rpc` defers run (LIFO), then `rpc` arena is bulk-freed here
}
```

### Lowered C++20

Region types and `r1 ⊔ r2` erase completely at compile time; `ctx` lowers to a plain `Context` pointer (which can later be elided when unused).

```cpp
#include <cstdint>
#include <memory_resource>
#include <string>
#include <string_view>

struct DeferNode {
    DeferNode* next;
    void (*fn)(void*);
};

struct Region {
    std::pmr::memory_resource* alloc;
    DeferNode* defer_head = nullptr;
    bool oom = false;

    // Non-throwing allocation: sets `oom = true` and returns `nullptr` on failure.
    template <typename T, typename... Args>
    T* try_alloc(Args&&... args) noexcept;

    ~Region() {
        for (auto* n = defer_head; n != nullptr; n = n->next) {
            n->fn(n + 1);
        }
    }
};

struct Context {
    Region* region;
};

struct Config { /* ... */ };
struct User   { /* ... */ };

struct Request {
    int32_t id;
    std::string_view path;
    const Config* app_config;
};

struct Cache {
    // Internally synchronized (const method using internal mutex).
    const User* get(Context* ctx, std::string_view key) const;
};

void log_path(const Request* req) {
    print(req->path);
}

std::string_view pick_path(const Request* a, const Request* b, bool cond) {
    return cond ? a->path : b->path;
}

Task<void> handle_rpc(Region* app,
                      const Config* config,
                      const Cache* cache,
                      std::string_view raw_path) {
    // Destruction order (reverse of declaration):
    // 1. `rpc_region` runs `defer_head` in LIFO order.
    // 2. `rpc_arena` bulk-frees all objects and `DeferNode`s in O(1).
    std::pmr::monotonic_buffer_resource rpc_arena(app->alloc);
    Region rpc_region{&rpc_arena};
    Context rpc_ctx{&rpc_region};

    auto* req = rpc_region.try_alloc<Request>(
        42,
        rpc_region.copy_string(raw_path),
        config
    );
    if (!req) co_return;

    auto user = co_await fetch_user(&rpc_ctx, cache, req);
    log_path(req);
}
```

---

## 9. Binding Identity (`let`, `let&`, `let!`) & Region-Native Collections

### Binding Identity vs. Storage Region
To prevent silent implicit deep copies without requiring a full borrow checker, local bindings distinguish **identity** (aliasing an existing place vs. materializing a distinct entity), which directly determines which region owns the binding's storage:

* **`let x = expr`** — Immutable, zero-copy binding:
  * If `expr` is a place (lvalue, e.g., `let h = a.hdr;` where `a: r.Ptr<Request>`), lowers to `const auto& h = a->hdr;` (zero copy; valid while `r` is alive).
  * If `expr` is a computation (rvalue, e.g., `let h = parse_header();`), lowers to `auto h = parse_header();` (owned in `block`; zero copy via C++17 copy elision).
* **`let& x = expr`** — Must alias an **existing mutable place** (`auto& x = a->hdr;`):
  * Compile-time error if `expr` is a temporary/rvalue or read-only `r.Ptr<T>`.
  * Preserves the source region: taking `&x` of `let& x = a.hdr;` produces `r.MutPtr<Header>` (still in `r`, not `block`).
* **`let! x = expr`** — Always creates a **distinct, owned entity** in the current `block` region (`auto x = ...`):
  * Copies if `expr` is an lvalue (making every intentional copy visible in source); moves/elides if `expr` is an rvalue.
  * Taking `&x` produces `block.MutPtr<T>` (cannot escape `block`).

### Region-Native Collections vs. STL Interop
C++ STL containers (`std::vector`, `std::string`, `std::unordered_map`) are designed around per-object heap ownership, implicit deep-copy constructors, and exceptions on OOM. Bapel's standard library should therefore provide **region-native collections** (`Slice 'r 't`, `String 'r`, `StringBuilder 'r`, `Vec 'r 't`, `Map 'r 'k 'v`) rather than relying on STL containers directly:

* **No implicit deep copies:** Region-native containers forbid implicit value copying and provide explicit `.clone_into(r)` instead.
* **Region-owned memory & OOM:** Allocate from `'r`, set sticky `r.oom = true` without exceptions, and require no per-object destructors in arena regions.
* **Container safety:** Enforce [Section 6](#6-container-invalidation-as-a-library-invariant) by construction.
* **STL as an interop boundary:** Keep `bapel.stl` / C++ FFI conversions (`std::span`, `std::string_view`, etc.) for calling external C++ libraries without letting STL copy semantics dictate Bapel's core language.

---

## 10. Future Extensions & Optimizations

1. **Eliding Unused `ctx` Parameters:** The compiler can omit `Context*` in C++20 for functions that never allocate or call `defer`.
2. **Explicit `using (r: Region)` Clauses:** If allocation visibility in function signatures becomes important later, `Context` can be refined into explicit `using` parameters.
3. **C++ FFI (`extern`):** External C++ functions omit the implicit `Context*` parameter.
