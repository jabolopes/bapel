# Implementing Regions in the Bapel Compiler (`regions_bpl.md`)

This document designs the concrete implementation plan for [regions.md](file:///usr/local/google/home/jabolopes/.gemini/jetski/scratch/bapel/designs/regions.md) inside the self-bootstrapped Bapel compiler, including missing language features, blockers, bootstrapping stages, and migrating the compiler's own `.bpl` codebase to regions.

---

## 1. Current Compiler Architecture

Bapel is a **self-bootstrapped** compiler targeting C++20:

| Layer | Implementation | Key Files |
| :--- | :--- | :--- |
| **Parser & AST** | C++ (ANTLR4) | `cpp_parser/bapel.g4`, `cpp_parser/ast_builder.h`, `ast/ast_*.h` |
| **Desugar & IR Bridge** | C++ | `comp/desugar.h`, `bin/ir_*.h` |
| **IR** | Bapel | `bapel/compiler/ir_kind.bpl`, `ir_type.bpl`, `ir_term.bpl`, `ir_decl.bpl`, `ir_base.bpl` |
| **Type System** | Bapel | `bapel/compiler/ts/` (`context.bpl`, `infer_kind.bpl`, `inferencer.bpl`, `subtype.bpl`, `unify.bpl`, `solver.bpl`, `typecheck.bpl`, `wellformed.bpl`, `reduce_type.bpl`) |
| **Module / Comp** | Bapel | `bapel/compiler/comp/` (`typecheck_module.bpl`, `rewrite_recursive_types.bpl`, `decl_utils.bpl`) |
| **C++20 Codegen** | Bapel | `bapel/compiler/codegen/` (`cpp_type.bpl`, `cpp_term.bpl`, `cpp_decl.bpl`, `cpp_anonymous_types.bpl`, `cpp_printer.bpl`) |
| **Runtime & STL** | C++20 headers + Bapel | `bapel/core*.h`, `bapel/stl*.h`, `bapel/core.bpl`, `bapel/stl.bpl` |
| **Bootstrap** | `Makefile` | `./bootstrap/bpl build bin.main` $\rightarrow$ `bpl`; `make bootstrap` promotes `bpl` $\rightarrow$ `bootstrap/bpl`; `make test` runs `./tests/test_runner` |

Today, Bapel's type system is System $F_\omega$ / $F_{<:}$ with kinds (`*`, `k1 -> k2`), recursive types (`mu_t`), traits, and subtyping (`subtype.bpl`). Pointers are currently untagged `&T` (`T*`), and recursive data structures in the compiler itself rely heavily on `SharedPtr` (`std::shared_ptr`).

---

## 2. Missing Language Features (Prerequisites)

Before regions can be used end-to-end, the following language features must be added:

### Required for v1 (Synchronous Regions)
1. **Read-Only vs. Mutable Pointers (`r.Ptr<T>` vs `r.MutPtr<T>`):**
   * Currently `bapel.g4` only has `&T` (which lowers to mutable `T*`).
   * We need distinct read-only (`const T*`, covariant) and mutable (`T*`, invariant) pointer types, plus `p.is_set()` (lowering to `p != nullptr`) with no comparison to `0`.
2. **Region Kind & Path-Dependent Types:**
   * `IrKind` currently only has `type_kind` (`*`) and `arrow_kind` (`k1 -> k2`). We need a **`region_kind`** (`Region`).
   * `IrType` needs path-dependent pointer types (`r.Ptr<T>`, `r.MutPtr<T>`), region join (`r1 ⊔ r2`), and erased/wildcard region parameters (`<r>`, `_`).
3. **Region Syntax & Statements:**
   * Region type declarations: `region Global (allocator = Dynamic);`, `region Module : Global (allocator = Arena);`.
   * Lexical region blocks: `region mod : global { ... }` and `with region global { ... }` (rebinding `ctx.region`).
   * Operations: `r.alloc<T>(expr)`, `r.defer(closure)`, `r.is_oom()`.
4. **`scope ['r: Region](ctx: Context 'r)` & FFI Boundary:**
   * Functions inside `scope ['r: Region](ctx: Context 'r)` (or explicitly taking `ctx: Context 'r`) receive `Context* ctx` in C++20; read-only `scope ['r: Region]` functions and pure FFI declarations (`// @bpl:`) omit `Context*`.
5. **Non-Throwing, Region-Backed STL Containers:**
   * `bapel/stl_vector.h`, `stl_string.h`, `stl_map.h`, `stl_set.h` currently wrap standard `std::vector`/`std::string`/`std::map`/`std::set` on the global heap.
   * They need region-backed (`std::pmr`) variants that respect `Region::oom` (sticky OOM flag, no exceptions) and follow the container invalidation invariant.
6. **`?` Operator (Optional Sugar for v1):**
   * Not strictly required for v1 (callers can write `if !p.is_set() { return ...; }`), but useful once OOM propagation is common. Note that `bapel/core.bpl` already defines `Result ['t, 'e]` and `ErrorCode::resource_exhausted`.

> **Syntax Note:** `cpp_parser/bapel.g4` uses ML-style space-separated type application (`Vector IrType`, `Result 't 'e`) and square brackets for type abstractions (`['a]`), not `<...>`. In actual Bapel syntax, region pointers and erased region parameters should follow this convention (e.g., `r.Ptr T`, `r.MutPtr T`, `['r1, 'r2]`).

### Deferred to Phase 2 (Concurrency)
* **`async` / `await` (C++20 coroutines)**, **structured `spawn` / `std::jthread`**, and **`Mutex<T>`** are not yet in `bapel.g4`.
* Because synchronous lexical regions do not depend on `async`/`await`, we should implement and bootstrap **synchronous regions first**, then layer structured concurrency + `Mutex<T>` on top.

---

## 3. Compiler Implementation Plan (Pass by Pass)

### 3.1 Runtime (`bapel/core_region.h`)
Add a small C++20 runtime header implementing:
* `DeferNode { DeferNode* next; void (*fn)(void*); }`
* `Region { std::pmr::memory_resource* alloc; DeferNode* defer_head = nullptr; bool oom = false; ... }`
  * Non-throwing `try_alloc<T>(args...) noexcept` (checks `oom`, allocates from `alloc`, sets `oom = true` and returns `nullptr` on failure).
  * `defer(fn)` (allocates `DeferNode` + closure state in `alloc`; returns `false` and sets `oom = true` on failure; atomic CAS push for shared regions).
  * `own(std::unique_ptr<T>)` / `own(std::shared_ptr<T>)` (built on `defer`: transfers C++ FFI object ownership to the region with zero copying, returning `T*` / `r.MutPtr T` or `nullptr` on OOM without leaking).
  * `~Region()` walking `defer_head` in LIFO order.
* `Context { Region* region; }`
* Built-in `Static` root region (for zero-copy string literals `String Static`) and 0-capacity stack-block `Region` (`std::pmr::null_memory_resource()`).
* Unified `Slice ['r, 't]` (`std::span<const T>`), `MutSlice ['r, 't]` (`std::span<T>`), and `String ['r]` (`std::string_view`).

### 3.2 Lexer, Parser, AST & Desugaring (C++)
* **`cpp_parser/bapel.g4`:** Add keywords `region`, `with`, `scope`, `defer`, `Ptr`, `MutPtr`, and grammar rules for:
  * Region declarations (`region Global (allocator = Dynamic);`, `region Module : Global (allocator = Arena);`).
  * Region blocks (`region mod : global { ... }`, `with region global { ... }`).
  * Scope blocks (`scope ['r: Region](ctx: Context 'r) { ... }`), desugared in `comp/desugar.h` by prepending `['r: Region]` (and `ctx: Context 'r` when present) to enclosed declarations and auto-applying `'r` when a single region is in scope (see [regions.md Section 7](file:///usr/local/google/home/jabolopes/.gemini/jetski/scratch/bapel/designs/regions.md#L130)).
  * Path-dependent pointer types (`id.Ptr type_`, `id.MutPtr type_`, `_.Ptr type_`).
* **`cpp_parser/ast_builder.h`, `ast/ast_*.h`, `comp/desugar.h`, `bin/ir_*.h`:**
  * Mirror the new AST nodes and lower them into the new `IrKind`, `IrType`, `IrTerm`, and `IrDecl` variants.
  * Keep `bin/ir_*.h` in strict lockstep with `bapel/compiler/ir_*.bpl`.

### 3.3 IR (`bapel/compiler/ir_*.bpl`)
* **`ir_kind.bpl`:** Add `region_kind ()` to `IrKind`.
* **`ir_type.bpl`:** Add `ptr_t { region: RegionExpr, elem: SharedPtr 't, is_mut: bool }` (where `RegionExpr` represents a region variable/path `r`, `ctx.region`, a stack block id, or a join `r1 ⊔ r2`).
* **`ir_term.bpl`:** Add `region_block { name, parent, allocator_kind, body }`, `with_region { target, body }`, `alloc_t { region, typ, value }`, `defer_t { region, closure }`, and `is_set_t { ptr }`.
* **`ir_decl.bpl`:** Add `region_decl { id, parent: Optional String, allocator_kind }`.

### 3.4 Type System (`bapel/compiler/ts/`)
* **`context.bpl` & `bind.bpl`:**
  * Track active region bindings and their parent edges (`Static <: global <: mod <: frame <: block`).
  * Enforce **path stability** (region bindings cannot be reassigned via `<-`).
  * Automatically push an implicit leaf stack region on every function body and `{ ... }` block.
* **`subtype.bpl`:**
  * Implement region outlives relation (`region_outlives(ctx, r1, r2)` via parent-chain traversal + join rules: `A <: (A ⊔ B)`, `(A ⊔ B) <: C` iff `A <: C` and `B <: C`).
  * Add pointer variance rules:
    * `r1.Ptr<T1> <: r2.Ptr<T2>` iff `r1 <: r2` and `T1 <: T2` (**covariant**).
    * `r1.MutPtr<T1> <: r2.MutPtr<T2>` iff `r1 == r2` and `T1 == T2` (**invariant**).
    * `r1.MutPtr<T> <: r2.Ptr<T>` iff `r1 <: r2` (**downgrade**).
* **`typecheck.bpl` & `inferencer.bpl`:**
  * **Store check:** Writing `S.Ptr<T>` into an object owned by region `R` requires `S <: R`.
  * **Escape check:** The return type of a `region mod { ... }` block or function cannot mention `mod` or `frame`/`block`.
  * **Field projection:** `&a.field` where `a: r.Ptr<S>` yields `r.Ptr<FieldType>`.
  * **Defer capture check:** Closures passed to `r.defer(...)` can only capture values or pointers from `S <: r`.
  * **If/else join:** Joining `r1.Ptr<T>` and `r2.Ptr<T>` produces `(r1 ⊔ r2).Ptr<T>`.

### 3.5 C++20 Codegen (`bapel/compiler/codegen/`)
* **`cpp_type.bpl`:** Erase `r.Ptr T` $\rightarrow$ `const T*`, `r.MutPtr T` $\rightarrow$ `T*`, `Slice 'r T` $\rightarrow$ `std::span<const T>`, `MutSlice 'r T` $\rightarrow$ `std::span<T>`, `String 'r` $\rightarrow$ `std::string_view`; erase `['r]` and `_` type parameters completely.
* **`cpp_decl.bpl`:** Pass `Context* ctx` for functions inside `scope ['r: Region](ctx: Context 'r)` (or explicitly taking `ctx`); omit `Context*` for read-only `scope ['r: Region]` and pure FFI functions.
* **`cpp_term.bpl`:**
  * Lower `region mod : global { ... }` to `monotonic_buffer_resource` + `Region` + `Context` RAII guards (in reverse destruction order so `defer_head` runs before arena teardown).
  * Lower `with region global { ... }` to a scoped `Context` rebinding.
  * Lower `r.alloc<T>(val)` to `r->try_alloc<T>(val)` and `p.is_set()` to `(p != nullptr)`.
  * Lower `r.defer(closure)` to `r->defer(...)` (or stack `ScopeExit` for 0-capacity stack blocks).

---

## 4. Blockers & Risks

1. **Lambda Capture-by-Reference (`[&]`) Blocker for `r.defer`:**
   * `print_lambda_term` in `bapel/compiler/codegen/cpp_term.bpl` (line 547) currently hardcodes `[&]` (capture all by reference).
   * Because a closure passed to `r.defer(...)` outlives the helper function's stack frame, `[&]` would capture dangling stack references even for plain value variables.
   * **Fix:** `r.defer` (and any escaping) closures must emit **`[=]`** (capture by value), paired with the type checker's `S <: r` capture check.
2. **Existing `&T` Code Compatibility During Migration:**
   * `bapel/core.bpl` (`Result`, `ErrorCode`) and `bapel/compiler/` use `self: &Self` everywhere (mutable `T*`), and `bapel/core_pointer.h` strips `const` with `const_cast`.
   * **Mitigation:** Keep legacy `&T` working completely unchanged alongside `r.Ptr T` / `r.MutPtr T` during Stage 1, and only deprecate/remove legacy `&T` after the compiler itself has migrated in Stage 3.
3. **C++20 `std::pmr` Exception Behavior:**
   * `std::pmr::polymorphic_allocator` throws `std::bad_alloc` by default. Bapel's `Region::try_alloc` and `pmr`-backed STL wrappers must catch or bypass throwing paths so `-fno-exceptions` builds work cleanly.
4. **C++ Frontend Bridge (`bin/ir_*.h` & `comp/desugar.h`):**
   * `bin/ir_type.h` directly reuses Bapel-generated `::IrTypeData<::IrType>` C++ types rather than duplicating struct layouts, so dual-IR sync is lightweight—only thin constructor helpers in `bin/ir_*.h` and desugaring in `comp/desugar.h` need to be updated when new IR variants are added.

---

## 5. Self-Bootstrapping Strategy

Because `bootstrap/bpl` compiles `bin.main` (`Makefile` line 57), the compiler **cannot use any new region syntax** until a new `bootstrap/bpl` binary exists that understands it.

### Stage 0: Baseline & Branching
* Create a dedicated feature branch (`git checkout -b regions`) so `main` remains untouched as a known-good fallback.
* Verify `make test` and `make all` pass cleanly on current `bootstrap/bpl`.

### Guardrails & Checkpointing Rules
* **Dedicated `regions` branch:** Keep `main` green and untouched; merge only after the full self-hosting fixpoint passes.
* **Strictly additive through Stage 1 & 2 (zero existing golden diffs):** Do not modify or remove existing `&T` (`Ptr`), `SharedPtr`, or `bapel.stl` until Stage 3. Any unexpected diff in existing `tests/testdata/` goldens during Stage 1 is a red flag that region logic leaked into non-region code.
* **Commit each sub-stage separately** (`1a`, `1b.1`–`1b.4`, `2`, and each Stage 3 subsystem) once `make bpl && make test` is green.
* **Keep `bootstrap/bpl` in dedicated commits** (Stage 2 and Stage 3 milestones) so `git checkout <last-good-commit> -- bootstrap/bpl` instantly recovers a working compiler.
* **Runtime execution tests under ASan/UBSan:** Pair `IsValidCpp` syntax checks with small runnable C++ tests compiled with `-fsanitize=address,undefined` for `Global::alloc`, bounded-buffer sticky `oom`, arena bulk-free, and LIFO `defer`.
* **Soundness-first negative tests (`bad_region_*.in`):** Every lattice rule in `1b.3` must ship with a negative test proving the compiler rejects it (escaping child `Ptr`, sibling `r1.Ptr` vs `r2.Ptr` mixup, `MutPtr` covariance, stack `&x` escaping `{ ... }`, upward stores, and reassigning region variables).
* **Double-bootstrap fixpoint check:** At Stage 2, run `make bootstrap && make` and verify the generated C++ in `out/` is identical across two consecutive bootstraps.

### Stage 1a: Single `Global` Region & Global `Context` Vertical Slice (Zero Compiler Churn)
Start with a single built-in **`Global`** region and a single global **`Context`** instance (`g_ctx`, initialized to `&g_global_region` at program entry and destroyed at process exit), exposed purely via `// @bpl:` FFI in `bapel/core_region.h` (just like `core_pointer.h` and `stl_memory.h`):
* **Zero parser/IR/codegen changes in Stage 1a:** Expose `GlobalPtr ['a]` (`const T*`), `GlobalMutPtr ['a]` (`T*`), `Global::alloc`, `Global::is_oom`, and `is_set` via `// @bpl:` declarations.
* **Minimal runtime:** `Region` starts as `{ std::pmr::memory_resource* alloc; bool oom = false; }` + non-throwing `try_alloc<T>()`.
* **Deferred to Stage 1b:** `r.defer(closure)` (avoids needing closure captures / `DeferNode` yet), region-native containers, and `?` operator sugar.
* Verify `make bpl && make test` (zero existing golden diffs) plus an ASan/UBSan runtime test allocating from `Global`, checking `is_set()`, and exercising sticky `oom`.

### Stage 1b: Incremental Language & Runtime Support (4 Sub-Stages, Still Without Migrating Compiler)
* **Stage 1b.1 — Runtime & Region-Native Types (ASan-tested):**
  * Add `DeferNode` + `r.defer(closure)` + `r.own(...)` to `Region`, `Static` + `Slice`/`MutSlice`/`String 'r`, and region-native collections (`Vec 'r 't`, `Map 'r 'k 'v`, `StringBuilder 'r`) with no implicit deep-copy constructors (keeping `bapel/stl_*.h` as a C++ interop boundary).
  * Verify with C++ runtime tests under `-fsanitize=address,undefined`.
* **Stage 1b.2 — Grammar, AST & Core IR:**
  * Add `region` declarations (`region Module : Global`), lexical `region mod : global { ... }` and `with region` blocks, `scope ['r: Region](ctx: Context 'r)`, path-dependent `r.Ptr T` / `r.MutPtr T`, and `let` / `let&` / `let!` binding identity.
  * Verify with parser & normalize goldens (zero diffs on existing tests).
* **Stage 1b.3 — Type System & Region Subtyping Lattice (Keeping the Trusted Core Tiny):**
  * **Reuse System $F_\omega$:** Add `Region` as a single new base kind (`IrKind`) alongside `*`; represent `r.Ptr T` / `r.MutPtr T` as ordinary type applications `RegionPtr r T` / `RegionMutPtr r T` (`Region -> * -> *`), and `scope ['r: Region]` as `forall ['r: Region]`.
  * **Pure ~20-line lattice helper:** Store a region-to-parent map in `Context` (tree rooted at `Static`); `region_outlives(ctx, a, b)` simply walks `b`'s parent chain up to `a`.
  * **Minimal `typecheck.bpl` / `subtype.bpl` (~50 LOC total):** `subtype.bpl` adds only `RegionPtr` covariance (`region_outlives`), `RegionMutPtr` invariance, and `RegionMutPtr r T <: RegionPtr r T`; `typecheck.bpl` checks `region_t` in ~5 lines (push `r` with parent `p`, check `body`, verify `r` is not free in `body`'s result type).
  * **Push elaboration into `desugar` & `inferencer.bpl`:** `scope` parameter threading, sibling joins (`r1 ⊔ r2`) on `if/else`/`match`, and implicit stack-block leaf regions are elaborated before `typecheck.bpl` runs.
  * Add direct unit tests (`RegionLatticeTest`) on the trusted core plus comprehensive positive and negative (`bad_region_*.in`) typecheck tests covering all lattice soundness rules.
* **Stage 1b.4 — C++20 Codegen:**
  * Lower `region` blocks, `scope ['r: Region](ctx: Context 'r)` parameter threading (omitting `Context*` for read-only `scope ['r: Region]` and pure FFI functions), `r.Ptr`/`r.MutPtr` erasure (`const T*` / `T*`), and `let` / `let&` / `let!` (`const auto&` / `auto&` / `auto`).
  * Verify `make bpl && make test` (`IsValidCpp` + ASan/UBSan runtime tests, zero existing golden diffs).

### Stage 2: Bootstrap Promotion
* Once all Stage 1 tests pass, run `make bootstrap` (`cp bpl bootstrap/bpl`).
* Run `make bpl && make test` again to verify **self-hosting fixpoint** (the new `bootstrap/bpl` compiles itself cleanly and passes all tests).

### Stage 3: Rewrite the Compiler to Use Regions
* Now that `bootstrap/bpl` supports regions, incrementally migrate the compiler's own `.bpl` modules to regions (Section 6 below), running `make bpl && make test && make bootstrap` at each milestone.

---

## 6. Rewriting the Bapel Compiler to Use Regions

Based on `bin/main.bpl` and `comp/session.h`, the Bapel compiler has a 5-region hierarchy:

```text
Global (Dynamic)                          // Entire `bpl` process
  └── Session : Global (Arena)            // Single compiler invocation / test run
        └── Module : Session (Arena)      // Per-module IR (`ir_*.bpl`)
              ├── Typecheck : Module      // Per-module/per-fn typechecking (`ts/`)
              └── Codegen : Module        // Per-module C++20 codegen (`codegen/`)
```

| Region | Parent | Allocator Strategy | C++20 Allocator | What Lives Here |
| :--- | :--- | :--- | :--- | :--- |
| **`Global`** | *(root)* | **Dynamic** (alloc + free) | `std::pmr::unsynchronized_pool_resource` (or `new_delete_resource`) | Process-level CLI `args` and top-level driver |
| **`Session`** | `Global` | **Arena** (bulk-freed per invocation/test) | `std::pmr::monotonic_buffer_resource(global.alloc)` | `comp::Session` (`Querier`, `ModuleFinder`, cached module signatures), `BazelTarget` build graph |
| **`Module`** | `Session` | **Arena** (bulk-freed on exit) | `std::pmr::monotonic_buffer_resource(session.alloc)` | Per-module IR: `IrDecl`, `IrFunction`, `IrTraitImpl`, `IrType`, `IrTerm`, `IrKind` |
| **`Typecheck`** | `Module` | **Arena** (bulk-freed before codegen) | `std::pmr::monotonic_buffer_resource(mod.alloc)` | `ContextNode` chains (`ts/context.bpl`), `UnificationState` (`ts/unify.bpl`), substitution maps |
| **`Codegen`** | `Module` | **Arena** (bulk-freed after writing `.h`/`.cc`) | `std::pmr::monotonic_buffer_resource(mod.alloc)` | `CppPrinter` buffers, `cpp_anonymous_types` tables, temporary formatted `String`s |

*(Because the compiler is single-threaded, `unsynchronized_pool_resource` avoids unnecessary mutex overhead on `Global`.)*

### Incremental Migration Order
1. **IR Nodes (`bapel/compiler/ir_kind.bpl`, `ir_type.bpl`, `ir_term.bpl`, `ir_decl.bpl`):**
   * Wrap each IR file in `scope ['r: Region](ctx: Context 'r) { ... }` and replace `SharedPtr IrKind`, `SharedPtr IrType`, `SharedPtr IrTerm` with `'r.Ptr IrKind`, `'r.Ptr IrType`, `'r.Ptr IrTerm` allocated from `ctx.region` (bound to `Module`).
   * Eliminates thousands of `std::shared_ptr` atomic ref-count operations and frees an entire module's IR in $O(1)$.
   * *Note:* When `Typecheck` attaches inferred `IrType`s to `IrTerm.typ` (which lives in `Module`), it must `with region mod { ... }` so `IrType mod` is allocated in `Module`, not `Typecheck`.
2. **Type Checker Context (`bapel/compiler/ts/context.bpl`):**
   * Replace `SharedPtr ContextNode` linked lists with `tc_reg.Ptr<ContextNode>` allocated from the typechecker's `Arena` region.
3. **Codegen (`bapel/compiler/codegen/`):**
   * Allocate temporary `String`s and `Vector`s in a per-module `Codegen` arena region, bulk-freed as soon as the `.h`/`.cc` files are written.
4. **Remove Legacy `&T` & `SharedPtr` from Compiler:**
   * Once all compiler `.bpl` files use `r.Ptr<T>` / `r.MutPtr<T>`, run `make bootstrap` and verify zero `SharedPtr` usage remains in `bapel/compiler/`.
5. **Migrate Compiler Collections & Bindings:**
   * Replace `bapel.stl` containers (`Vector`, `String`, `UnorderedMap`) in `bapel/compiler/` with region-native `Vec 'r 't`, `String 'r`, `StringBuilder 'r`, `Map 'r 'k 'v` (explicit `.clone_into r`, no implicit deep-copy constructors), and adopt `let` / `let&` / `let!` so place reads and in-place mutations are zero-copy by default.

---

## 7. Technical Debt

1. ~~**Eliminate synthetic `__region_alloc_<r>` / `__region_is_oom_<r>` / `__region_defer_<r>` names:**~~ Resolved — replaced with first-class `RegionHandle 'r` (`bapel::Region*`) and ordinary FFI methods `RegionHandle::alloc`, `RegionHandle::is_oom`, `RegionHandle::defer`; `region r : p { ... }` binds both region `r` and term `r: RegionHandle r`.
2. ~~**Region-only polymorphic functions in headers:**~~ Resolved — `cpp_decl.bpl` now checks `has_non_region_type_params`, emitting prototypes in `.h`/`_private.h` and definitions in `.cc` for region-only polymorphic functions.
3. ~~**Move IR nodes from `GlobalPtr` to `Module : Session` (`'m.Ptr`):**~~ Resolved — all IR types (`IrKind 'm`, `IrType 'm`, `IrTerm 'm`, `IrDecl 'm`, `IrFunction 'm`, `IrTraitImpl 'm`, `IrFile 'm`, `IrModule 'm`, `IrTypedModule 'm`) and compiler passes (`ts/`, `comp/`, `codegen/`) are now statically parameterized over `'m: Region` with `RegionHandle 'm` (zero `GlobalPtr` / `GlobalMutPtr` / `SharedPtr` in `bapel/compiler/`).
4. ~~**First-class Bapel collections & `stl::` demotion:**~~ Resolved — Bapel's region-backed collections are now first-class (`Vec 'r 'a`, `Map 'r 'k 'v`, `String 'r`, `StringBuilder 'r`, `Slice 'r 'a`, `MutSlice 'r 'a`) and STL collections live under `stl::` (`stl::vector`, `stl::map`, `stl::unordered_map`, `stl::set`, `stl::unordered_set`, `stl::deque`, `stl::string`). *(String literals remain `StringView` for now.)*
5. ~~**Region variance / coercion (`'r1 : 'r2`):**~~ Resolved — extended `subtype_check_impl` (`ts/subtype.bpl`) and `try_join_region_types` (`ts/unify.bpl`) to support covariance and lattice joins for `RegionPtr`, `Slice` (including `MutSlice` downgrade), and `RegionString`, tested in `tests/testdata/in/region_lattice.in`.
6. ~~**Migrate remaining IR/compiler STL collections:**~~ Resolved — made `Vec`, `Map`, and `StringBuilder` region-owned copyable handles, migrated all scratch `stl::map`s in `ts/`, `comp/`, and `codegen/` to `Map`, and migrated all vector fields in `IrType`, `IrTerm`, `IrDecl`, `IrSignature`, `IrFunction`, `IrTraitImpl`, and `ts/bind.bpl` to `Vec 'm` (zero `stl::vector` fields in IR AST/type/decl/function nodes).
7. ~~**Refactor `inferencer.bpl`:**~~ Resolved — extracted `auto_deref_term`, `lookup_projection_field`, and `infer_projection` helpers from the `projection` match arm in `bapel/compiler/ts/inferencer.bpl`.

---

## 8. Future Ergonomics & Follow-Ups

1. ~~**Local `let` type inference:**~~ Resolved — `let x = expr;` infers types via unconstrained existentials + `i64`/`f64` numeric literal defaulting + unsolved `let` diagnostics, and `bapel/compiler/` has been migrated (~2,915 annotations removed).
2. ~~**Call-site type-argument inference:**~~ Resolved — verified bidirectional call-site inference for `Vec::mk`, `Vec::empty`, `Map::mk`, `Set::mk`, `Optional::none`, `Optional::make_optional`, `Result::ok`, and `Result::err` (`call_infer.in`), and removed ~595 redundant `[...]` annotations in `bapel/compiler/`.
3. **Ambient region / scoped type aliases in `scope ['m: Region]`:** Allow a default region inside `scope` (or local `type` aliases) so nested region-indexed types like `Vec 'm (TypeParam 'm (IrType 'm))` can be written concisely.
4. **Inferred `variant { tag = val }` types:** Infer the variant type from expected type (matching `struct { ... }`).
5. **String literals as `String Global`:** Migrate string literals from `StringView` to `String Global` (`bapel::RegionString`), eliminating `stl::string::from_view "..."` boilerplate.
6. ~~**Drop `'r.MutPtr` wrappers around handle collections:**~~ Resolved — removed `'r.MutPtr` / `'m.MutPtr` indirection around `Vec`, `Map`, and `StringBuilder` handles in `Context`, `UnificationState`, and `CppPrinter`.
7. **Closure / anonymous function lifetimes (`A ->['r] B`):**
   - A lambda's lifetime is determined by its captures:
     - No captures (or only region-free plain values): lifetime is `Static` (identical to a top-level `fn`).
     - Captures referencing regions `'r1, 'r2, ...`: lifetime is the innermost (shortest-lived) region among all captures (`meet('r1, 'r2, ...)`).
   - Because `Static :> Global :> parent :> child`, `A ->[Static] B` is automatically a subtype of `A ->['r] B` for any `'r`.
   - Returning a closure that captures `r` from `region r : p { ... }` is automatically rejected by the existing escape check because `r` appears in `A ->[r] B`.
   - Capturing raw stack `Ptr T` (`&x`) must either be disallowed in escaping closures or unified with region-tracked stack borrows.
8. **Second-class (non-escaping) `Ptr T` (`&T`) + `RegionPtr` coercion:**
   - Restrict `Ptr T` (`&T`) to downward borrows only: allowed as function/method parameters and local borrows, but **disallowed** as function return types, struct/variant/tuple/collection fields, or captures in escaping closures.
   - Anything that needs to be stored or returned uses `RegionPtr 'r T` / `RegionMutPtr 'r T`.
   - Auto-coerce `RegionPtr 'r T` (and `RegionMutPtr 'r T`) to `&T` at call sites to eliminate `.as_raw ()` boilerplate while keeping function signatures free of extra borrow lifetime parameters.
