# Concurrency & Parallelism in Bapel

This document designs Bapel's concurrency model, grounding it in Bapel's
region-based memory management and targeting **a multithreaded Bapel compiler**
as the first milestone (followed by high-performance servers and games).

---

## 1. Design Principles

1. **Every region is strictly single-owner and lock-free:**
   - There is no ambient `Global` allocation (`global_alloc` has been removed).
   - `region r : Global { ... }` opens a fresh, thread-local, isolated arena on
     the current thread; allocation and deallocation require **zero mutexes**
     in `bapel/region_runtime.h`.
2. **Explicit synchronization boundaries:**
   - Where shared mutable state is needed across unrelated regions (e.g. a
     shared cache across RPCs), synchronization is **statically visible and
     enforced** in the type system via `Mutex` / `RwLock` with scoped lock
     regions.
3. **No `async`/`await` function coloring:**
   - All concurrency APIs use direct, synchronous-looking style so **stackful
     fibers** (e.g., `minicoro`) can be layered underneath later for async I/O
     without changing caller code.

---

## 2. Region Communication Patterns

### 2.1 Parent → Child (Scoped Read-Only Sharing)
A `pool.scope` call opens a local region `'s` on the calling thread (a child of
the calling thread's region `'r`) and **blocks until all spawned tasks finish**:
- Workers can safely read already-finished data in `'r` via immutable borrows
  (`&T`) with zero copying and zero locks.
- Because `'s` (and `'r`) stay alive until every worker joins, no data needs to
  be cloned into `Global`.

### 2.2 Child → Parent ($O(1)$ Region Move / Merge)
When a worker produces an output graph (e.g. `AstSourceFile` or
`IrTypedModule`), the child scope gives each worker a private, lock-free output
region `'out` and merges it into the parent's region once when the task returns:

```bapel
let asts: Vec 'm (AstSourceFile 'm) = pool.parallel_map (
  mod_reg,
  &paths,
  fun ['out: Region] (out_reg: RegionHandle 'out, path: &String 'r) -> AstSourceFile 'out {
    region tmp : Global {
      parser_ffi::parse_ast_file (out_reg, path)
    }
  }
);
```

Under the hood:
- Each worker allocates its scratch work in `'tmp` (freed immediately) and its
  final result in a private, lock-free `task_out` region (`'out`).
- When the worker returns, the scope acquires a lock **once** to splice
  `task_out`'s slab list into `mod_reg` in **$O(1)$** (`mod_reg.merge(task_out)`)
  and store the result in `results[i]`.
- Because `f` is polymorphic in `'out`, the worker cannot leak `out_reg` or mix
  it with another thread's region — zero contention during work, zero cloning,
  and synchronous-looking caller code.

### 2.3 Unrelated Regions (e.g. RPC `'req` ↔ Shared `'cache`)
When two unrelated regions interact concurrently (e.g. a short-lived RPC
handler `'req` reading from a long-lived `'cache` that supports concurrent
evictions), wrap the shared state in **`RwLock` / `Mutex` with a scoped lock
region**:

```bapel
type Cache ['c: Region] = struct {
  reg: RegionHandle 'c,
  entries: Map 'c (String 'c) (String 'c)
}

fn handle_rpc ['req: Region] (
  req_reg: RegionHandle 'req,
  cache: &RwLock Cache,
  key: String 'req
) -> String 'req {
  // Read path: concurrent readers; `'c` is scoped ONLY to this callback
  let hit: Optional (String 'req) = cache.read (
    fun ['c: Region] (c: &Cache 'c) -> Optional (String 'req) {
      match c.entries.get key {
        some val => some (val.clone_into req_reg) // clone into `'req`
        none ()  => none ()
      }
      // Returning `some val` (`String 'c`) directly is a compile error:
      // `'c` cannot escape the `read` callback.
    }
  );

  match hit {
    some resp => resp
    none () => {
      let resp = compute_response (req_reg, key);

      // Write path: exclusive lock; `c.reg` allocation is lock-free
      cache.write (fun ['c: Region] (c: &Cache 'c) -> () {
        let k = key.clone_into c.reg;
        let v = resp.clone_into c.reg;
        c.entries.insert (k, v);
      });

      resp
    }
  }
}
```

- Accessing `Cache` requires `cache.read(...)` / `cache.write(...)`, statically
  signaling every concurrent boundary.
- Because `'c` is bound inside `f` and cannot appear in `R`, the region checker
  **forbids returning pointers into `'cache`** out of the lock — forcing
  callers to return value types or explicitly `clone_into (req_reg)`.
- `c.reg` is only ever allocated into under exclusive `write` access, so the
  region itself needs zero internal synchronization.

---

## 3. Core Primitives (`bapel.thread` & `bapel.sync`)

- **`ThreadPool`:** Fixed-size pool of OS worker threads (`N = os::num_cpus ()`)
  created once at startup and reused across compiler phases (avoiding per-task
  thread-creation overhead and core oversubscription).
- **`pool.scope` & combinators:**
  - `pool.scope (fun (s: &Scope 's) -> ...)` — structured fork-join barrier.
  - `pool.parallel_map` / `pool.parallel_for` — synchronous-looking wrappers
    for embarrassingly parallel phases (parsing, codegen).
- **`Mutex T` / `RwLock T`:** Data-wrapping locks with scoped callbacks.

---

## 4. Closures

### 4.1 Capture Semantics: Always Capture by Value (`[=]`)
- Bapel closures (`fun (x: T) -> ...`) capture outer variables **by value**
  (shallow copy of handles/primitives), rather than by C++ reference (`[&]`).
- This prevents dangling references when a closure is spawned from inside a
  `for` loop or outlives the local binding.
- To mutate a local variable from inside a closure, explicitly capture a
  pointer (`&x` / `'r.MutPtr T`).

### 4.2 Closure Conversion & Region Lifetimes
Conceptually, a closure lowers to:
- An **environment struct** `Env` holding all captured values (valid while the
  intersection of its captured regions is alive).
- A **`Static` code function** `(env: &Env, args...) -> Ret`.

When type-erased behind a uniform callable type `Fn 'c (A -> B)`:
- `Env` is allocated in region `'c` (e.g. `'s` for `pool.scope`).
- Every region captured inside `Env` must outlive `'c` — enforced by Bapel's
  existing struct region rules.
- Non-capturing functions have region `Static` and coerce to any `'c`.

---

## 5. First Milestone: Multithreaded Bapel Compiler

Based on `make bench` (~18k LOC `bin.main`: `parse ~1.0s`, `infer+typecheck ~540ms`, `codegen ~80ms`):

1. **Phase 1 — Closures (`[=]` capture):**
   - Switch C++ closure codegen from `[&]` to `[=]` and verify all tests pass.
2. **Phase 2 — `bapel.thread` & `bapel.sync`:**
   - Implement `ThreadPool`, `pool.scope`, `parallel_map`, `Mutex T`, and
     `RwLock T` backed by C++ `std::thread` / `std::mutex` /
     `std::condition_variable`.
3. **Phase 3 — Isolated Region Move / Merge:**
   - Add $O(1)$ slab-list splice (`region.merge(other)`) in
     `bapel/region_runtime.h` so workers can return isolated output regions
     without cloning.
4. **Phase 4 — Parallelize Compiler Phases:**
   - Parallelize **parsing** (`parallel_map`), **DAG typechecking**, and
     **codegen** (`parallel_map`). (Phases 2–4 can use monomorphic C++ FFI
     helpers before higher-rank `forall` callbacks land in Phase 5.)
5. **Phase 5 — Region-Parameterized & Higher-Rank Closure Types:**
   - Track captured region lifetimes (`Fn 'r (A -> B)`) and higher-rank
     region-polymorphic callbacks (`fun ['c: Region] ...`) in the typechecker
     so escaping closures and lock-region leaks are statically rejected.

---

## 6. Open Questions, Blockers & Risks

1. **Higher-rank polymorphic callbacks & lambdas (`fun ['c: Region] ...`):**
   - `pool.parallel_map` and `RwLock::read` require higher-rank `forall ['c: Region]`
     in function parameters and polymorphic lambdas, which Bapel does not yet
     support (and C++ `std::function` cannot directly represent without
     monomorphization or erasing `'c` to `bapel::Region*`).
2. **Read-only vs. mutable `&T` (`RwLock::read` soundness):**
   - Bapel currently has only `&T` (`Ptr T`) with no immutable-vs-mutable
     distinction, so `cache.read` cannot statically stop a reader from mutating
     `Cache`. Either start with `Mutex` only, or pass `'c.Ptr (Cache 'c)` /
     add immutable borrows.
3. **Preventing concurrent capture of `RegionHandle`:**
   - Nothing yet prevents a `ThreadPool` closure from capturing the parent's
     `RegionHandle 'm` by value and allocating into it from multiple workers.
     `RegionHandle` needs to be non-shareable across threads.
4. **Implementing $O(1)$ `region.merge(other)` in `bapel/region_runtime.h`:**
   - `std::pmr::monotonic_buffer_resource` cannot splice internal slabs.
     Options: store `std::vector<std::unique_ptr<ArenaRegion>>` on `Region`
     (`O(1)` move) or replace `monotonic_buffer_resource` with a small custom
     slab-list arena. Either way, `defer_head` must also be spliced so
     destructors run when the parent region exits.
5. **C++ `[=]` lambda capture migration:**
   - Verify whether any existing closures in `bapel/` or `tests/` mutate a
     captured local variable (which would need `&x` under `[=]`).
6. **ANTLR4 C++ runtime thread-safety:**
   - Verify under TSan that concurrent `parser_ffi::parse_ast_file` calls are
     thread-safe against ANTLR4's shared static ATN/DFA caches.
7. **Deterministic diagnostics:**
   - Ensure parallel parsing/typechecking collects errors per-index so output
     order stays deterministic.
