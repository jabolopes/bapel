# Future Features & Long-Term Work

This document collects potential language and compiler features deferred for the long term.

## Roadmap

**Goal:** Mature Bapel to the point where it can be used to build **high-performance servers** and **games** (at minimum).

### Milestones
- **Example gRPC Server:** Build a working, high-performance gRPC server in Bapel to stress-test networking/FFI, region-based request lifetimes, error handling, and concurrency/performance.
- **Example Game:** Build a working game in Bapel to stress-test real-time frame/arena allocation, graphics/audio FFI, low-latency loops, and ergonomics.

### Ecosystem & Tooling Questions to Solve
- **Compiler Packaging & Distribution:** How `bpl` and its standard library / runtime headers are packaged, installed, and invoked outside this repository.
- **Modular Software Composition & Versioning:** How external packages/modules are declared, composed, and versioned across projects.

---

## 1. External C++ Library & Linker Support in `bpl build`

**Priority:** High  
**Status:** Open (unblocks gRPC server)

### Motivation
Building a Bapel gRPC server requires linking external C++ libraries (`grpc++`, `protobuf`, `absl`, etc.) and including generated C++ headers (`*.pb.h`, `*.grpc.pb.h`). Currently `bpl build` generates `out/BUILD` with hardcoded rules for Bapel modules and `antlr4`.

### Planned Direction
- Support declaring external C++ libraries, include paths, and linker flags (or Bazel dependencies) cleanly in `workspace.bpl` / module `flags`.
- Ensure `bpl build` propagates external `copts`/`linkopts`/deps into generated `out/BUILD` targets.

---

## 2. Support Building Library Modules with `bpl build`

**Priority:** High  
**Status:** Deferred

### Motivation
Currently, `bpl build <module>` (`bin/main.bpl`) always generates a Bazel `cc_binary` rule for the requested top-level module. Building a library module that does not define `main` (e.g., `./bpl build bapel.compiler.codegen.cpp`) compiles all C++ sources cleanly but fails at the final link step with `undefined reference to 'main'`.

### Planned Direction
Detect whether the top-level module defines a `main` function (e.g. via the queried/typechecked declarations):
- If `main` is present, emit a `cc_binary` rule and copy the resulting executable to `out/<module>`.
- If `main` is absent, emit a `cc_library` rule and build it with Bazel so library modules can be typechecked and compiled standalone without link errors.

---

## 3. Region-Scoped Closures & Anonymous Function Lifetimes

**Priority:** High  
**Status:** Proposed

### Motivation
Anonymous functions / lambdas (`fun (x: T) -> ...`) currently lower to C++ `[&]` lambdas without tracking the region lifetimes of captured variables in the type system. As a result, the typechecker cannot prevent a closure that captures a value or handle from region `'r` from escaping `'r`, nor represent heap/region-allocated closures safely.

### Planned Direction
- Integrate captured region lifetimes into closure/function types (e.g., `fn['r](A) -> B` or region-bounded closure types) so a closure capturing variables from `'r` cannot outlive `'r`.
- Distinguish non-capturing function pointers (valid in `Static`) from capturing closures (bounded by the intersection / shortest lifetime of captured regions).
- Support region-allocated closure environments (using `RegionHandle 'r`) when closures need to be stored in data structures or returned into an outer region.

---

## 4. Compiler Packaging, Distribution & External Dependencies (`deps/`)

**Priority:** High  
**Status:** Open (deferred until needed in practice)

### Motivation
To use Bapel outside this repository and compose external C++/Bapel libraries (e.g., `grpc++`, `minicoro`, or third-party Bapel packages), we need a unified story for distributing `bpl` + its standard library and wiring external dependencies.

### Planned Direction (Filesystem-Driven)
- **`bpl` stays strictly offline and filesystem-driven:** no `deps { ... }` syntax, no internet fetching, and no building external Bazel BCR / CMake packages inside `bpl build`.
- **`deps/` layout:** External packages live under `deps/<pkg>@<ver>/{upstream,source,lib}/`:
  - `upstream/`: optional raw checkout/tarball.
  - `source/`: Bapel-ready source tree (`<mod>.bpl` + `.bpl`/`.h`/`.cc`).
  - `lib/`: precompiled artifacts (`<mod>.bpl`, `<mod>.h`, `<os>-<arch>/lib<mod>.a` or `.lib`).
- **File symlinks at standard module paths:** Expose modules via `.bpl -> .bpl` file symlinks (e.g., `mydep.bpl -> deps/mydep@v1.0.0/lib/mydep.bpl`); switching `source` ↔ `lib` only repoints the symlink without editing importing `.bpl` files.
- **Compiler changes needed:**
  1. Resolve `canonical(baseFile)` before computing `baseFileDir` so relative `impls` and `-I` paths inside symlinked `.bpl` files resolve inside `deps/<pkg>@<ver>/{source,lib}/`.
  2. Support `"<name>.bpl.lib"` in `impls` (OS-portable archive lookup) and `bpl build --lib <mod>`.

### Open Questions to Revisit
- Distributing `bpl` + `stdlib/bapel/` (e.g., GitHub Releases tarballs, `$BAPEL_HOME` / binary-relative stdlib lookup).
- Transitive / diamond dependencies when `upstream/` has its own `deps/` (flat workspace-root hoisting vs. tooling).
- Relative `-Iinclude` staging in Bazel's sandbox (symlink into `out/` as `hdrs` + `includes`).
- Generic functions in precompiled Bapel libraries (`lib<mod>.a` vs. `<mod>.h`).

---

## 5. Extended Pattern Matching

**Priority:** Medium  
**Status:** Deferred (beyond Phase 1 of [`designs/pattern-matching.md`](pattern-matching.md))

### Potential Extensions
* **Literal & primitive matching:** Support `match` on `i8`, `i64`, `bool`, and `StringView` (e.g., `match ch { 'a' => ..., '0' => ..., _ => ... }`).
* **Nested & destructuring patterns:** Tuple/struct destructuring inside arms (e.g., `cons (x, xs) => ...`, `app { fun, arg } => ...`), or-patterns (`a | b => ...`), and match guards (`lit x if x > 0 => ...`).
* **`if let` & `matches!`:** Desugared single-tag matching (see Section 6.5 of [`designs/pattern-matching.md`](pattern-matching.md)).

---

## 6. `ImplDecl` Well-Formedness Checking in `ts/wellformed.h`

**Priority:** Medium  
**Status:** Deferred

### Motivation
Currently `IrDeclCase::ImplDecl` only appears in `import_decls` (already typechecked in its defining module), so `ts::is_wellformed_decl` in `ts/wellformed.h` returns `true` for `ImplDecl`. If `ImplDecl` is ever used for local declarations or validated standalone, `is_wellformed_decl` should check all types inside it.

### Planned Fix
In `ts::is_wellformed_decl` (`case ir::IrDeclCase::ImplDecl`):
- Verify `decl.impl_decl` is non-null, with no duplicate `type_params` or duplicate method names.
- Enter scope with `impl_decl->type_params`, and validate `is_wellformed_type` on `type_name` (and `trait_type` for `TraitImpl`).
- For each method signature, bind its `type_params` and validate `is_wellformed_type` on all `args` and `ret_type`.

---

## 7. Implicit `bapel.core` Import & Runtime Headers

**Priority:** Medium  
**Status:** Deferred

### Motivation
Certain core runtime types and helpers (e.g., `bapel/core_variant.h` for `bapel::Variant`, `Ptr`, `core::for`) are needed by generated C++ even in modules that do not explicitly `import bapel.core`. Currently `core_variant.h` is listed in `bapel/core.bpl`'s `impls`, which only exposes it to Bazel targets that import `bapel.core`.

### Planned Direction
Have the compiler implicitly import `bapel.core` (or attach a core runtime `cc_library` dependency automatically) for any module that does not explicitly import it.

---

## 8. `Clone` / `CloneInto` Trait (Region-Aware Cloning)

**Priority:** Medium  
**Status:** Proposed

### Motivation
Copying region-parameterized values across regions currently requires hand-written boilerplate (e.g., `bapel/compiler/ir_clone.bpl` for `Pos`, `IrKind`, `IrType`, `IrDecl`, alongside ad-hoc `Vec::clone_into` and `String::from_view`).

### Planned Direction
- Define a standard `Clone` / `CloneInto` trait in `bapel.core` (supporting both same-region `clone` and cross-region `clone_into(self: &Self, dst: RegionHandle 'dst)`).
- Implement it for built-in primitives, `String`, `Vec`, `Map`, `Set`, `Optional`, and `Result`.
- Eventually support compiler-derived `Clone` / `CloneInto` for `struct` and `variant` types to eliminate manual cloning boilerplate like `ir_clone.bpl`.

---

## 9. Second-Class (Non-Escaping) `&T` Borrows

**Priority:** Medium  
**Status:** Open

### Motivation
Naked `Ptr T` (`&T`) currently carries no region parameter, so the typechecker cannot prevent returning `&local_var` or storing `&local_var` into a `Global` struct.

### Planned Direction
- Enforce that `&T` is a second-class (non-escaping) borrow: valid only in function parameters and local bindings, never in return types or struct/variant/collection fields.
- Migrate existing `-> &T` helpers (e.g., `Vec.get_ptr`, `RegionMutPtr.as_raw`) to return `'r.MutPtr T` / `'r.Ptr T`.

---

## 10. Proper Numeric Literal Typing (Replace `forall ['a] 'a`)

**Priority:** Medium  
**Status:** Open

### Motivation
Numeric literals (`1`, `42`, `3.14`) currently have type `forall ['a] 'a`, which is overly general (e.g., an unconstrained `'a` can unify with non-numeric types, and unannotated tuples like `(1, 2)` infer `(forall ['a] 'a, forall ['a] 'a)`).

### Planned Direction
- Constrain integer and floating-point literals with dedicated numeric bounds/traits (e.g. `forall ['a: Integer] 'a` / `forall ['a: Float] 'a`) or concrete literal types with bidirectional coercion, defaulting unconstrained integer/float literals to `i64` / `f64`.

---

## 11. Zero-Initialized Plain-Data Types (No Constructors or Destructors)

**Priority:** Medium  
**Status:** Open

### Motivation
Bapel should not have C++-style constructors or destructors on types — types are plain data, and resource cleanup is handled explicitly via regions and `RegionHandle::defer`. At the same time, values must **always be initialized** (defaulting to zero / `null` when not explicitly initialized) to prevent uninitialized-memory UB and eliminate `-Wsometimes-uninitialized` warnings in generated C++.

### Planned Direction
- Keep Bapel types free of custom constructors/destructors (plain data + region `defer` for cleanup).
- Ensure C++ codegen value-initializes (`{}`) all declared locals and struct fields so no value is ever left uninitialized.

---

## 10. Mutually Recursive Types (SCC & Bekić's Theorem)

**Priority:** Low  
**Status:** Deferred (Phase 2 of [`designs/recursive-types.md`](recursive-types.md))

### Motivation
Phase 1 of [`designs/recursive-types.md`](recursive-types.md) supports self-recursive types (including regular generic self-recursive types like `Tree ['a]`) via a $\mu$-binder (`MuType`) in Core IR. Mutually recursive type aliases—such as `Expr` $\leftrightarrow$ `Stmt` or a variant referencing named payload structs that refer back to the variant—are currently rejected during topological sorting:

```bapel
pub type AppData = struct {
  fun: SharedPtr Expr,
  arg: SharedPtr Expr
}

pub type Expr = variant {
  lit i64,
  app AppData
}
```

### Workarounds Today
- Inline anonymous `struct { ... }` directly inside `variant` arms, or
- Parameterize helper structs over the recursive type (e.g. `type AppData ['e] = struct { fun: SharedPtr 'e, arg: SharedPtr 'e }`, then use `AppData Expr` inside `Expr`).

### Planned Design
1. **SCC Detection:** Replace cycle rejection in `topo_sort_alias_decls` with Tarjan's / Kosaraju's strongly connected component (SCC) decomposition.
2. **Bekić Elimination:** Desugar each mutually recursive SCC $\{A_1, \dots, A_n\}$ into nested `MuType` binders by substituting one alias into the next (standard in System $F_\omega^\mu$).
3. **C++ Codegen:** Emit forward declarations for all aliases participating in an SCC before their definitions in `CppPrinter::print_decls`.

---

## 11. Abstract Type Definitions (`pub type T` + Private `type T = ...`)

**Priority:** Low  
**Status:** Deferred (documented in [`designs/modules.md`](modules.md))

### Motivation
Allow a module to export an opaque type (`pub type T`) while providing a private definition (`type T = ...`) visible only within the same module (base and implementation files), hiding the internal representation from importing modules. Currently `Context::is_wellformed` rejects defining an `AliasDecl` with the same name as an existing `NameDecl`.

---

## 12. Platform-Specific File Selection in `impls`

**Priority:** Low  
**Status:** Deferred (mentioned in [`designs/modules.md`](modules.md))

### Motivation
Allow conditional selection of implementation files (e.g., `*_linux.bpl`, `*_macos.bpl`) in a module's `impls` section so platform-specific definitions can satisfy shared module-level declarations.

---

## 13. Module-Qualified Imports and C++ Namespaces

**Priority:** Low  
**Status:** Deferred (`export` $\to$ `pub` in normalized IR is done; module-qualified access & C++ namespaces deferred)

### Motivation
* Currently, imported symbols from different modules share a flat namespace with no way to disambiguate colliding names.
* C++ uses `namespace`s to avoid polluting the global namespace, whereas Bapel uses module imports.

### Planned Design Direction
1. **Preserve defining `ModuleID`** on imported symbols.
2. **Suffix-qualified module access:** Importing `bapel.compiler.ir` makes `IrType` accessible as `IrType` (when unambiguous), `ir.IrType`, `compiler.ir.IrType`, or `bapel.compiler.ir.IrType`—no explicit import-aliasing syntax required by default.
3. **Coexistence with C++ namespaces (`module.ns::sym`):** Use `.` for Bapel module paths and `::` for C++ / inherent / trait namespaces (e.g., `stl.fs::read_file`). Pure Bapel modules can emit into `namespace a::b::c { ... }`, while `@bpl` C++ FFI declarations keep their existing C++ namespaces (e.g. `::fs::read_file`).

---

## 14. Operator Overloading via Traits

**Priority:** Low  
**Status:** Deferred

### Motivation
Currently, operators (`+`, `-`, `*`, `/`, `==`, etc.) are built-in polymorphic terms registered in `new_default_context()` (`comp/typecheck_module.h`).

### Planned Direction
Support type-directed operator overloading in `ts/inferencer.h` (e.g., rewriting `a + b` to `Add::add(&a, &b)` for custom types implementing `Add`, while keeping primitive arithmetic direct).

---

## 15. ANTLR Bapel Backend (Self-Hosted Grammar Generation)

**Priority:** Low  
**Status:** Planned (currently using the C++ ANTLR4 target in `cpp_parser/` + `ast/`).

### Problem

The language grammar is maintained declaratively in `cpp_parser/bapel.g4` and compiled with ANTLR4's C++ target (`-lantlr4-runtime`). Replacing it with a hand-written Bapel lexer/parser would break the declarative `.g4` workflow and require maintaining grammar changes manually in imperative code.

### Proposed Design

- Implement a **Bapel backend/target for ANTLR4** (and a minimal Bapel runtime library) that generates Bapel `.bpl` lexer, parser, and visitor/listener code directly from `.g4` grammars.
- Generate the Bapel compiler's own parser from `cpp_parser/bapel.g4` into `bapel.compiler.parser`, retiring the C++ `cpp_parser/` generated files and the `-lantlr4-runtime` dependency while keeping `bapel.g4` as the single source of truth for the language syntax.

---

## 16. Operator & Expression Precedence Golden Tests

**Priority:** Low  
**Status:** Proposed.

### Problem

As new expression forms (such as postfix `?`) are added to `cpp_parser/bapel.g4`, it is easy to introduce subtle precedence surprises between binary operators, unary `!`/`-`, juxtaposition function application (`foo x`), type application (`f [T]`), dereference/address-of (`*x`, `&x`), projection (`x.y`), and postfix operators.

### Proposed Design

- Add a dedicated parser golden test (e.g., `tests/testdata/in/precedence.bpl`) that lists representative expressions across all precedence tiers side-by-side with their fully parenthesized parsed output, serving as both a human-readable precedence reference and a regression test for `bapel.g4`.

---

## 17. Unify Core IR Control Flow with Direct Style + Join Points

**Priority:** Low  
**Status:** Proposed.

### Problem

Core IR (`IrTermData`) currently has separate term variants for each control-flow construct (`for_t`, `break_t`, `continue_t`, `return_t`, `try_t`), each requiring special-case handling across typechecking, solving, hoisting, and C++ codegen.

### Proposed Design

- Adopt **Direct Style + Join Points** (as in GHC Core — Maurer et al., *"Compiling without Continuations"*, PLDI 2017):
  - `join j(x: T) = body in expr` (and recursive `join rec`) defines a local tail-only join point.
  - `jump j(val)` transfers control to an enclosing join point `j` with `val` (never returning to the jump site).
- Desugar `return`, `for`, `break`, `continue`, `?`, labeled loops, `break value`, and `ast_cond_match` fallback branches into `join`/`jump` (removing the `capture_by_ref` workaround on `IrTermData::lambda`).
- Lower `join`/`jump` directly to C++ local variables + `goto` labels (or `while (true)` for recursive joins) with zero closure allocation and full C++ RAII/destructor safety (since jumps only exit inner scopes).

---

## 18. Expand `?` Operator (`Optional`, Error Conversion, and `trait Try`)

**Priority:** Low  
**Status:** Proposed (follow-up to `designs/errors.md` Phase 1).

### Phase 2: Additional Built-in Types & Error Conversion
- Extend `?` to `Optional ['t]` in functions returning `Optional ['u]`.
- Support automatic error-type conversion (e.g., via a `From`/`Into` trait) when the operand's error type differs from the enclosing function's error type.

### Phase 3: Trait-Based `?` (`trait Try`)
- Generalize `?` via a trait (similar to Rust's `Try` trait) so any user-defined or external type (including `Result`, `Optional`, or `absl::Status` / `absl::StatusOr<T>` in an optional `bapel.absl` library) can opt into `?` propagation without compiler hardcoding:
  ```bpl
  trait Try ['t, 'e] {
    fn is_ok(self: &Self) -> bool
    fn unwrap_ok(self: Self) -> 't
    fn from_err(e: 'e) -> Self
  }
  ```

---

## 19. Move Semantics, Explicit `Clone`, and Zero-Copy Borrowing

**Priority:** Low  
**Status:** Proposed (closely related to `designs/regions.md`).

### Problem

Silent implicit deep copies of heap-owning values are one of the largest sources of performance regressions in Bapel (as observed while profiling the self-hosted compiler):
- `let decls: Vector IrDecl = (*m).decls;` silently deep-copies an entire `Vector`.
- `let d: IrDecl = list.get i;` silently copies elements instead of borrowing `&IrDecl`.
- `match (*node).bind { tag u => ... }` binds `u` by value, requiring a copy of the matched payload because Bapel cannot yet forbid mutating the scrutinee while `u` aliases it.

### Proposed Design

- **Distinguish `Copy` vs. move-only types:**
  - Trivial value types (`i8`..`i64`, `f32`, `f64`, `bool`, `()`, `&T`, `StringView`, and aggregates of `Copy` types) copy implicitly.
  - Heap-owning types (`Vector`, `String`, `Map`, `UnorderedMap`, `Set`, `SharedPtr`, and structs/variants containing them) are **move-only** and require an explicit `.clone()` call to deep-copy.
  - Moving out of a borrowed pointer (`let v = (*m).decls;`) is a compile-time error, nudging callers to borrow (`&((*m).decls)`) or explicitly `.clone()`.
- **Zero-copy `match` & indexing:**
  - Pair with regions/borrowing (`designs/regions.md`) so `match` borrows its scrutinee immutably and supports by-reference arm bindings (`tag &u` / `match &expr`), eliminating payload copies.
  - Make `Vector` / `Map` indexing return `&T` by default (like `get_ptr`) so reading elements never copies accidentally.

---

## 20. Value-Based Fixed-Size Arrays (`[T, N]`)

**Priority:** Low  
**Status:** Proposed

### Motivation
`bapel/core_array.h` was removed because it only supported hardcoded size-10 arrays (`['a, 10]`) via FFI helpers (`arr::mk`, `arr::get`, `arr::set`) and was not integrated with regions or general compile-time sizes.

### Planned Direction
Design native value-based fixed-size arrays (`[T, N]`) with array literal construction, indexing, and region/slice interoperability.

---

## 21. Trait `impl`s for Unit `()` and Tuple Types

**Priority:** Low  
**Status:** Open

### Problem
`impl Formatter for ()` is currently rejected with `invalid type in impl: ()` because `check_trait_impl_in_ctx` (`typecheck_module.bpl`) requires `ti.type_name.base_name () != ""`, which only matches named types (`name_t` / `app_t`).

### Planned Fix
Allow `tuple_t` (including unit `()`) as trait `impl` targets in `typecheck_module.bpl`, `querier.bpl`, and `cpp_decl.bpl` (mapping `()` to `std::monostate` and `(A, B)` to `std::tuple<A, B>`).

---

## 22. Compiler Performance & Throughput

**Priority:** Low  
**Status:** Proposed

### Current Baseline (`make bench`, ~18k LOC `bin.main`)
- **Timing:** ~2.7s wall / ~2.5s user (~7,300 LOC/s user)
- **Memory:** ~313 MB Peak RSS (`mod_reg` 183 MB peak / 619 MB total; `tc_reg` 35 MB peak / 124 MB total)
- **Phase breakdown:** `parse ~1.8s (67%)` | `infer ~438ms (16%)` | `typecheck ~164ms (6%)` | `normalize ~95ms (3%)` | `codegen ~97ms (3%)` | `MemMgmt ~46ms (1.7%)`

### Already Completed
- `Context` 2-level module maps (`mod_aliases`/`mod_consts`/`mod_terms`) and `trait_impls` pre-filtering by `base_name`.
- Copy-on-write `IrType::substitute_var`, `RenameContext` + `Subtype` struct in `subtype.bpl`.
- Eliminated `add_fresh_type` allocations in `wellformed.bpl` and `infer_kind.bpl`.
- Copy-on-write `UnificationState::solve_type` in `unify.bpl` (cumulative: -131 MB Peak RSS, `mod_reg` 1.06 GB → 619 MB).

### Remaining Bottlenecks (from phase timers & `gprof`)
1. **Parser (`~1.8s`, 67% of wall time):** ANTLR4 C++ runtime dominates compile time. Replacing it with a hand-written lexer + recursive-descent/Pratt parser (in Bapel or C++) is the single largest lever for throughput.
2. **Inferencer / lazy zonking (`~438ms`, 16%):** `UnificationState::solve_type` is now copy-on-write, but `inferencer.bpl` / `unify.bpl` still call it eagerly at many steps. Switching to union-find / on-demand head dereferencing with path compression and a single zonking pass at the end of inference would cut remaining inferencer overhead.
3. **Repeated `is_wellformed_type_res` & `Map` lookups:** `subtype` re-checks well-formedness of both types on every call, and `lookup_const`/`lookup_alias` perform repeated hash lookups. Cache or skip redundant well-formedness checks on already-validated types.
4. **Lazy `mu` unfolding in `subtype`:** Extend `RenameContext` to also hold lazy `mu`-unfold bindings (`var -> &IrType`) so asymmetric `mu` unfolding (`mu 'a. T <: U`) avoids allocating via `unfold_mu`.

---

## 23. Low-Level IR (LIR) Between Typecheck and Codegen

**Priority:** Low  
**Status:** Proposed

### Motivation
Today, `bapel/compiler/codegen/cpp/` directly consumes the high-level polymorphic `IrTypedModule` and has to handle anonymous type hoisting (`cpp_anonymous_types.bpl`), `inherents::` / `traits::` struct wrappers, and expression-oriented control flow (emitting `[&]() { ... }()` IIFE lambdas for `if`/`match`/blocks in expression position).

Introducing a backend-agnostic **LIR** (`AST → IR → LIR → C++` / C / LLVM) separates lowering from code emission, turning codegen into a thin, mechanical pretty-printer.

### Planned Lowerings (`IR → LIR`)
- **Statement vs. expression flattening:** Separate statements from simple expressions, lowering expression-position blocks, `if`, and `match` into temp locals + assignments (eliminating `[&]() { ... }()` IIFE lambdas in C++).
- **Anonymous type hoisting:** Hoist anonymous `struct` / `variant` types to named top-level `LirTypeDecl`s (moving `cpp_anonymous_types.bpl` out of C++ codegen).
- **Inherent `impl`s → plain functions:** Lower inherent methods to plain top-level functions (removing `struct inherents::...`).
- **Monomorphization & traits (optional / future):** Specialize generic functions and resolve `Trait.method` calls to concrete functions so backends only see plain, non-template functions and structs (also eliminating C++ template-parameter vs. value-parameter shadowing, currently worked around via `__bpl_T_` prefixing in C++ codegen).
- **Control-flow & region lowering:** Lower `region`, `try ?`, and `match` into explicit lifecycle and tag-switch statements.

---

## 24. Named Struct Literals & Nominal Struct-Variants (Retiring Anonymous Structs)

**Priority:** Medium  
**Status:** Implemented (`struct TypeName { ... }`, nominal `Variant.tag` lifting including self-recursive variants, and `anonymous_types.bpl` deleted; optional shorthand `TypeName { ... }` / `Variant.tag { ... }` can follow later)

### Motivation
Today, `struct { field = val }` creates an anonymous structural type in `ts/`, while C++ codegen emits nominal `struct Foo` declarations and hoists anonymous structs via a ~550-line pass (`bapel/compiler/codegen/cpp/anonymous_types.bpl`). This structural-vs-nominal mismatch causes:
- C++ codegen failures (`no member named '__anonym_...'` across modules, unnamed struct conversion errors when `Vec.mk` infers an anonymous struct).
- Boilerplate dummy `let` bindings (`let je: JobErrors 'creg = struct { errs = v }; je`) just to give a nominal type to an expression in `sync region` or `Vec.push`.
- Inability to call methods on freshly constructed structs without first binding them to a typed `let`.

Tuples `(a, b)` already cover ad-hoc positional grouping and multi-returns cleanly (`std::tuple<A, B>` in C++), so standalone anonymous structs provide little value relative to their complexity.

### Planned Design
1. **Named struct literals:** Construct nominal structs directly with `TypeName { field = val, ... }` (inferring region/type arguments from field values, e.g. `JobErrors { errs = v }`, `PhaseTimers { normalize_ns = 0, ... }`).
2. **Nominal inline struct-variants (`Variant.tag`):**
   For a variant with inline struct fields:
   ```bapel
   pub type IrDeclData = variant {
     term_decl { id: String 'm, typ: IrType 'm },
     ...
   }
   ```
   - **Type position:** `IrDeclData.term_decl 'm` names the nominal payload struct (emitted in C++ as a nested `IrDeclData::term_decl` struct, with no `__anonym_<hash>` mangling).
   - **Constructor:** The auto-generated constructor `IrDeclData.term_decl(val: IrDeclData.term_decl 'm) -> IrDeclData 'm` takes that nominal struct.
   - **Shorthand:** `IrDeclData.term_decl { id = id, typ = typ }` constructs the `IrDeclData.term_decl 'm` struct and wraps it into `IrDeclData 'm` in one step.
3. **Retire standalone anonymous `struct { ... }` types** (keeping tuples `(a, b)` intact) and remove `bapel/compiler/codegen/cpp/anonymous_types.bpl`.
