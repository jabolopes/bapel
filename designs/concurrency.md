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
   - Under `--san` (`BAPEL_REGION_SAN`), `region_runtime.h` instruments every
     region to abort immediately on concurrent access, double-destroy,
     access-after-destroy, or chunk leaks.
2. **Explicit synchronization boundaries (`SyncRegion`):**
   - Because shared mutable resources are heap memory (regions), **the region
     itself is the unit of synchronization** via `SyncRegion`.
   - A `SyncRegion 'p T` lives in a parent region `'p`, owns its own `std::mutex`,
     its own private `ArenaRegion`, and a root value `T 'c` allocated in that
     region. The only way to access `RegionHandle 'c` or `&T 'c` is inside
     `.lock(...)`.
3. **No `async`/`await` function coloring:**
   - All concurrency APIs use direct, synchronous-looking style so **stackful
     fibers** (e.g., `minicoro`) can be layered underneath later for async I/O
     without changing caller code.

---

## 2. Region Communication Patterns

### 2.1 Parent → Child (Scoped Read-Only Sharing)
A `pool.run_scope` call blocks until all spawned tasks finish:
- Workers can safely read already-finished data in parent regions via immutable
  borrows (`&T`) with zero copying and zero locks.
- Because parent regions stay alive until every worker joins, no data needs to
  be cloned into `Global`.

### 2.2 Child → Parent ($O(1)$ Region Move / Merge)
When a worker produces an output graph (e.g. `AstSourceFile` or
`IrTypedModule`), `pool.parallel_map` gives each worker a private, lock-free
output region (`task_out`) and merges it into the parent's region once when the
task returns:

```bapel
let results = pool.parallel_map (
  reg,
  &items,
  fn (out_reg: RegionHandle reg, x: &i64) {
    let sb = StringBuilder.mk out_reg;
    format (&sb, "item-{*x}");
    sb.freeze ()
  }
);
```

Under the hood:
- Each worker allocates its final result in a private, lock-free `ArenaRegion`
  (`task_out`) and any scratch work in a local `region tmp : Global`.
- When the worker returns, `parallel_map` acquires a lock **once** to move
  `task_out` into `dst_reg`'s `owned_children_` in **$O(1)$**
  (`dst_reg->merge(std::move(task_out))`, automatically recursive for nested
  `parallel_map` calls) and store the result in `slots[i]`.

### 2.3 Shared Mutable State (`SyncRegion`, e.g. RPC `'req` ↔ Shared `Cache`)
When multiple threads need to read and mutate shared state (e.g. RPC handlers
sharing a `Cache`), the shared struct lives in a parent region `'p` (read-only)
and holds its mutable data inside a **`SyncRegion`**:

```bapel
type CacheMap ['c: Region] = Map 'c (String 'c) (String 'c)

type Cache ['p: Region] = struct {
  max_size: i64,                    // immutable metadata in parent region `'p`
  entries: SyncRegion 'p CacheMap   // mutable map in its OWN locked region `'c`
}

fn handle_rpc ['p: Region, 'req: Region] (
  req_reg: RegionHandle 'req,
  cache: &Cache 'p,
  key: String 'req
) -> String 'req {
  // `'c` is scoped ONLY to this callback — returning `String 'c` directly
  // is a compile error, forcing `val.clone_into req_reg`.
  let hit: Optional (String 'req) = cache.entries.lock (
    fn ['c: Region] [key, req_reg] (reg: RegionHandle 'c, m: &CacheMap 'c) {
      match m.get key {
        some val => some (val.clone_into req_reg)
        none ()  => none ()
      }
    }
  );
  ...
}
```

- **No two locks can race on the same region:** every shared mutable resource
  owns its own dedicated region + mutex bundled together.
- **No escaping pointers:** because `'c` is bound inside the callback and
  cannot appear in the return type, the region checker forbids returning
  pointers into `'c` out of `.lock(...)`.
- **Automatic cleanup:** when parent region `'p` exits, `SyncRegion 'p`
  destroys its `std::mutex` and private `ArenaRegion`.

---

## 3. Core Primitives (`bapel.thread` & `bapel.sync`)

- **`ThreadPool` (`bapel.thread`):**
  - `ThreadPool.mk n` / `ThreadPool.global ()` (fixed-size pool of `num_cpus()`
    OS worker threads, created once and reused across compiler phases).
  - `pool.run_scope (fn (s: &Scope) { ... })` — structured fork-join barrier.
  - `pool.parallel_for` / `pool.parallel_map` — synchronous-looking combinators.
- **`Mutex 'r 'a` (`bapel.sync`):**
  - Region-allocated data-wrapping mutex (`mutex_mk (reg, val)`,
    `m.lock (fn (v: &'a) { ... })`).
  - Bare lock when needed: `Mutex 'r ()`.

---

## 4. Closures

### 4.1 Capture Semantics
- **Current (Phase 1, done):** user lambdas (`fn (...) { ... }`) emit C++
  `[=](...) mutable` (capture by value / shallow copy), while `ast_cond_match`'s
  internal `$fb` fallback closures keep `[&]` via `capture_by_ref` (tracked for
  removal under Join Points in `designs/features.md` #17).
- **Long-term (Phase 5):** **explicit capture lists** (e.g. `fn [x, &y] (...) { ... }`),
  because either implicit capture-by-value or implicit capture-by-reference
  breaks the notion of identity under mutability.

### 4.2 Closure Conversion & Region Lifetimes (Phase 5)
Conceptually, a closure lowers to:
- An **environment struct** `Env` holding all captured values (valid while the
  intersection of its captured regions is alive).
- A **`Static` code function** `(env: &Env, args...) -> Ret`.

When type-erased behind a uniform callable type `Fn 'c (A -> B)`:
- `Env` lives in `'c` and every region captured inside `Env` must outlive `'c`.
- Non-capturing functions have region `Static` and coerce to any `'c`.
- Higher-rank `forall ['c: Region]` binders erase completely at runtime in C++
  (lowering to plain `std::function` with zero template complexity).

---

## 5. Implementation Status

1. **Phase 1 — Closures (`[=] mutable` capture):** **Done** (`cc1995df`, `7afdf3ae`).
2. **Phase 2 — `bapel.thread` & `bapel.sync`:** **Done** (`92db96ab`, `509867b1`, `c83607e2`) — `ThreadPool`, `Scope`, `parallel_for`, `parallel_map`, region-allocated `Mutex 'r 'a`.
3. **Phase 3 — Isolated Region Move / Merge & `--san` Checks:** **Done** (`e87b2c8b`, `4f2f8884`) — $O(1)$ recursive `Region::merge` + `BAPEL_REGION_SAN` concurrent-access / double-destroy / chunk-leak checks.
4. **Phase 4 — Multithreaded Bapel Compiler:** **Done** (`b9b68748`, `2432519e`) — cross-module parallel compilation in `bin/main.bpl` (`bpl build --codegen-only bin.main` dropped from `1880ms` → `1220ms–1260ms`, `-35%` wall time).
5. **Phase 5 — Static Concurrency & Closure Safety (Next):**
   - **Done:** Explicit closure capture lists (`fn [x, &y] (...) { ... }`, `55a1cd96`).
   - **Done:** Higher-rank `forall ['c: Region]` callbacks & `SyncRegion 'p T` (`63ee202e`), dogfooded in `bin/main.bpl`.
   - Syntactic sugar: `sync region creg : parent { ... }` desugaring to `sync_region_mk` (and naming the `ArenaRegion` `"creg"` in `--stats`).
   - Region-scoped closure types (`Fn 'r (A -> B)`) + non-capturable `RegionHandle` across thread boundaries.
