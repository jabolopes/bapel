# Future Features & Long-Term Work

This document collects potential language and compiler features deferred for the long term.

---

## 1. Mutually Recursive Types (SCC & Bekić's Theorem)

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

## 2. Extended Pattern Matching

**Status:** Deferred (beyond Phase 1 of [`designs/pattern-matching.md`](pattern-matching.md))

### Potential Extensions
* **Wildcard payload binding (`nil _ => 0`):** Allow `_` as the payload variable name in a tag arm without emitting a C++ `auto &_ = std::get<idx>(...);` binding (avoiding unused-variable warnings).
* **Literal & primitive matching:** Support `match` on `i8`, `i64`, `bool`, and `StringView` (e.g., `match ch { 'a' => ..., '0' => ..., _ => ... }`).
* **Nested & destructuring patterns:** Tuple/struct destructuring inside arms (e.g., `cons (x, xs) => ...`, `app { fun, arg } => ...`), or-patterns (`a | b => ...`), and match guards (`lit x if x > 0 => ...`).
* **`if let` / `matches!` & variant constructor shorthand:** Across `bapel/compiler/` (10.7k LOC), checking a single variant tag or unwrapping `Optional` requires 4-line `match` boilerplate (`let is_ffi: bool = match f.case_val { file_ffi _ => true, _ => false };`), and constructing a variant repeats `variant { IrFileCase file_base = () }` instead of `IrFileCase::file_base ()`. Adding `if let tag x = expr { ... }`, `matches!`, and `Variant::tag(val)` constructor shorthand would significantly reduce boilerplate.

---

## 3. Abstract Type Definitions (`pub type T` + Private `type T = ...`)

**Status:** Deferred (documented in [`designs/modules.md`](modules.md))

### Motivation
Allow a module to export an opaque type (`pub type T`) while providing a private definition (`type T = ...`) visible only within the same module (base and implementation files), hiding the internal representation from importing modules. Currently `Context::is_wellformed` rejects defining an `AliasDecl` with the same name as an existing `NameDecl`.

---

## 4. Platform-Specific File Selection in `impls`

**Status:** Deferred (mentioned in [`designs/modules.md`](modules.md))

### Motivation
Allow conditional selection of implementation files (e.g., `*_linux.bpl`, `*_macos.bpl`) in a module's `impls` section so platform-specific definitions can satisfy shared module-level declarations.

---

## 5. Module-Qualified Imports and C++ Namespaces

**Status:** Deferred (`export` $\to$ `pub` in normalized IR is done; module-qualified access & C++ namespaces deferred)

### Motivation
* Currently, imported symbols from different modules share a flat namespace with no way to disambiguate colliding names.
* C++ uses `namespace`s to avoid polluting the global namespace, whereas Bapel uses module imports.

### Planned Design Direction
1. **Preserve defining `ModuleID`** on imported symbols.
2. **Suffix-qualified module access:** Importing `bapel.compiler.ir` makes `IrType` accessible as `IrType` (when unambiguous), `ir.IrType`, `compiler.ir.IrType`, or `bapel.compiler.ir.IrType`—no explicit import-aliasing syntax required by default.
3. **Coexistence with C++ namespaces (`module.ns::sym`):** Use `.` for Bapel module paths and `::` for C++ / inherent / trait namespaces (e.g., `stl.fs::read_file`). Pure Bapel modules can emit into `namespace a::b::c { ... }`, while `@bpl` C++ FFI declarations keep their existing C++ namespaces (e.g. `::fs::read_file`).

---

## 6. Accurate Source Positions for `@bpl:` FFI Declarations (`<stdin>:1`)

**Status:** Deferred

### Motivation
When `comp::query_source_file` parses `@bpl:` FFI declarations from C++ `.h` headers (`comp/querier.h`), it currently passes `"<stdin>"` as the filename and parses each line as line 1 (`parser::parse_decl(decl_text, "<stdin>")`). As a result, normalized/typechecked golden test outputs and error messages show `/* <stdin>:1 */` instead of the actual header filename and line number.

### Planned Fix
Track the 1-based line number while scanning `.h` files in `comp::query_source_file`, pass the real header `filename` to `parser::parse_decl`, and set `decl.pos.begin_line` / `decl.pos.end_line` to the actual line number in the `.h` file.

---

## 7. `ImplDecl` Well-Formedness Checking in `ts/wellformed.h`

**Status:** Deferred

### Motivation
Currently `IrDeclCase::ImplDecl` only appears in `import_decls` (already typechecked in its defining module), so `ts::is_wellformed_decl` in `ts/wellformed.h` returns `true` for `ImplDecl`. If `ImplDecl` is ever used for local declarations or validated standalone, `is_wellformed_decl` should check all types inside it.

### Planned Fix
In `ts::is_wellformed_decl` (`case ir::IrDeclCase::ImplDecl`):
- Verify `decl.impl_decl` is non-null, with no duplicate `type_params` or duplicate method names.
- Enter scope with `impl_decl->type_params`, and validate `is_wellformed_type` on `type_name` (and `trait_type` for `TraitImpl`).
- For each method signature, bind its `type_params` and validate `is_wellformed_type` on all `args` and `ret_type`.

---

## 10. Revisit Trait Method Qualification Syntax (`Size::size` vs `Size.size`)

**Status:** Deferred

### Motivation
Currently, trait methods are qualified with `::` (e.g., `Size::size`), and `Context::add_symbol` flattens each `TraitDecl` method into an individual `TermDeclBind` named `Trait::method`.

### Open Design Question
Evaluate whether `Size::size` is the right syntax, or whether a projection-based syntax like `Size.size` (where `Size` is a trait and `.size` is a projection on that trait) is cleaner and more consistent with the rest of the language — and how that interacts with `TraitBind` vs synthesized `TermDeclBind`s in `ts/context.h`.

---

## 11. Operator Overloading via Traits

**Status:** Deferred

### Motivation
Currently, operators (`+`, `-`, `*`, `/`, `==`, etc.) are built-in polymorphic terms registered in `new_default_context()` (`comp/typecheck_module.h`).

### Planned Direction
Support type-directed operator overloading in `ts/inferencer.h` (e.g., rewriting `a + b` to `Add::add(&a, &b)` for custom types implementing `Add`, while keeping primitive arithmetic direct).

---

## 12. Implicit `bapel.core` Import & Runtime Headers

**Status:** Deferred

### Motivation
Certain core runtime types and helpers (e.g., `bapel/core_variant.h` for `bapel::Variant`, `Ptr`, `core::for`) are needed by generated C++ even in modules that do not explicitly `import bapel.core`. Currently `core_variant.h` is listed in `bapel/core.bpl`'s `impls`, which only exposes it to Bazel targets that import `bapel.core`.

### Planned Direction
Have the compiler implicitly import `bapel.core` (or attach a core runtime `cc_library` dependency automatically) for any module that does not explicitly import it.

---

## 13. Support Building Library Modules with `bpl build`

**Status:** Deferred

### Motivation
Currently, `bpl build <module>` (`bin/main.bpl`) always generates a Bazel `cc_binary` rule for the requested top-level module. Building a library module that does not define `main` (e.g., `./bpl build bapel.compiler.codegen.cpp`) compiles all C++ sources cleanly but fails at the final link step with `undefined reference to 'main'`.

### Planned Direction
Detect whether the top-level module defines a `main` function (e.g. via the queried/typechecked declarations):
- If `main` is present, emit a `cc_binary` rule and copy the resulting executable to `out/<module>`.
- If `main` is absent, emit a `cc_library` rule and build it with Bazel so library modules can be typechecked and compiled standalone without link errors.

---

## 16. [Bug] Cross-Module Construction of `variant` Tags with Anonymous-Struct Payloads

**Status:** Open (currently worked around by defining constructor methods inside the defining module, e.g. `IrType::new_*` and `IrDecl::new_*` in `bapel.compiler.ir`).

### Problem

When a `pub type` in module `A` defines a `variant` whose tag payload is an anonymous struct (e.g. `app_t struct { fun: SharedPtr 't, arg: SharedPtr 't }` in `IrTypeData`), constructing that variant tag from an importing module `B` (e.g. `variant { (IrTypeData IrType) app_t = struct { fun = ..., arg = ... } }`) fails or produces mismatched C++ anonymous struct types (`__anonym_<hash>`).

### Context / Workaround

In `bapel.compiler.ir`, we added constructor methods (`IrType::new_app`, `IrType::new_fun`, `IrDecl::new_alias`, etc.) so `bapel.compiler.codegen.cpp` can construct `IrType` and `IrDecl` values without instantiating anonymous-struct variant payloads across module boundaries.

### Proposed Fix

Ensure anonymous-struct payloads inside exported `variant` definitions are either:
1. Resolved to the exact same canonical `__anonym_<hash>` type across modules (including identical `#ifndef __anonym_<hash>_DEFINED` guards and identical type-var parameterizations), or
2. Constructed via the variant tag's named payload type / generated helper without requiring the caller module to re-synthesize a matching anonymous struct.

---

## 17. ANTLR Bapel Backend (Self-Hosted Grammar Generation)

**Status:** Planned (currently using the C++ ANTLR4 target in `cpp_parser/` + `ast/`).

### Problem

The language grammar is maintained declaratively in `cpp_parser/bapel.g4` and compiled with ANTLR4's C++ target (`-lantlr4-runtime`). Replacing it with a hand-written Bapel lexer/parser would break the declarative `.g4` workflow and require maintaining grammar changes manually in imperative code.

### Proposed Design

- Implement a **Bapel backend/target for ANTLR4** (and a minimal Bapel runtime library) that generates Bapel `.bpl` lexer, parser, and visitor/listener code directly from `.g4` grammars.
- Generate the Bapel compiler's own parser from `cpp_parser/bapel.g4` into `bapel.compiler.parser`, retiring the C++ `cpp_parser/` generated files and the `-lantlr4-runtime` dependency while keeping `bapel.g4` as the single source of truth for the language syntax.

---

## 19. Collection Iteration (`for x in vec`)

**Status:** Proposed (native `for`, `break`, `continue`, and `return` are already implemented).

### Problem

Iterating over a `Vec` currently requires manual index loops (`let n = v.size (); let i = 0; for i < n { let x = v.get i; ... i <- i + 1; }`).

### Proposed Design

- Add `for elem in collection { ... }` (backed by a simple `Iterable` / index protocol) to eliminate manual index boilerplate.

---

## 21. String Interpolation & `String` / `StringView` Ergonomics

**Status:** Proposed.

### Problem

Across `bapel/compiler/`, there are ~585 occurrences of `String::from_view` / `.append` / `.view ()`. Building an error message or emitting formatted text requires 5–10 lines of imperative mutation because string literals are `StringView`, `String::append` only accepts `StringView`, and temporary `String` values must be bound to a `let` before calling `.view ()`.

### Proposed Design

- Add string interpolation (e.g., `f"method \"{id}\" has type {act_type}"`) or a `Display`/`ToString` trait + `+` concatenation for `String` / `StringView`.
- Allow `String::append` (or a formatting helper) to accept both `String` and `StringView` without explicit `.view ()` conversions.

---

## 23. Operator & Expression Precedence Golden Tests

**Status:** Proposed.

### Problem

As new expression forms (such as postfix `?`) are added to `cpp_parser/bapel.g4`, it is easy to introduce subtle precedence surprises between binary operators, unary `!`/`-`, juxtaposition function application (`foo x`), type application (`f [T]`), dereference/address-of (`*x`, `&x`), projection (`x.y`), and postfix operators.

### Proposed Design

- Add a dedicated parser golden test (e.g., `tests/testdata/in/precedence.in`) that lists representative expressions across all precedence tiers side-by-side with their fully parenthesized parsed output, serving as both a human-readable precedence reference and a regression test for `bapel.g4`.

---

## 25. Unify Core IR Control Flow with Direct Style + Join Points

**Status:** Proposed.

### Problem

Core IR (`IrTermData`) currently has separate term variants for each control-flow construct (`for_t`, `break_t`, `continue_t`, `return_t`, `try_t`), each requiring special-case handling across typechecking, solving, hoisting, and C++ codegen.

### Proposed Design

- Adopt **Direct Style + Join Points** (as in GHC Core — Maurer et al., *"Compiling without Continuations"*, PLDI 2017):
  - `join j(x: T) = body in expr` (and recursive `join rec`) defines a local tail-only join point.
  - `jump j(val)` transfers control to an enclosing join point `j` with `val` (never returning to the jump site).
- Desugar `return`, `for`, `break`, `continue`, `?`, labeled loops, and `break value` into `join`/`jump`.
- Lower `join`/`jump` directly to C++ local variables + `goto` labels (or `while (true)` for recursive joins) with zero closure allocation and full C++ RAII/destructor safety (since jumps only exit inner scopes).

---

## 26. Expand `?` Operator (`Optional`, Error Conversion, and `trait Try`)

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

## 27. Move Semantics, Explicit `Clone`, and Zero-Copy Borrowing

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

## 28. Optional Unity `main.cc` Build Mode

**Status:** Proposed.

### Motivation
Now that every Bapel module is isolated under `namespace modules::<module_id>` (with private symbols under `::internal` and anonymous types deduplicated under `::anonymous::` with `BAPEL_ANONYMOUS_<hash>` include guards), multiple module `.cc` files can be `#include`d into a single translation unit without symbol collisions.

### Planned Direction
Keep per-module `.h` / `_private.h` / `.cc` generation for C++ interop, and add an optional unity build flag to `./bpl build` that emits a single `main.cc` `#include`-ing all module `.cc` files:
- Heavy C++ headers (STL, runtime headers, etc.) are parsed once per build instead of once per module.
- Enables cross-module inlining without LTO.







---

## 29. Value-Based Fixed-Size Arrays (`[T, N]`)

**Status:** Proposed

### Motivation
`bapel/core_array.h` was removed because it only supported hardcoded size-10 arrays (`['a, 10]`) via FFI helpers (`arr::mk`, `arr::get`, `arr::set`) and was not integrated with regions or general compile-time sizes.

### Planned Direction
Design native value-based fixed-size arrays (`[T, N]`) with array literal construction, indexing, and region/slice interoperability.

---

## 30. Preserve Type Alias Names During Elaboration (High Priority)

**Status:** Proposed (High Priority)

### Motivation
During type inference and unification (`inferencer.bpl` / `reduce_type.bpl`), type aliases (e.g. `Point = struct { x: i64, y: i64 }`) and recursive `mu_t` types are eagerly unfolded into their structural forms and written back onto elaborated `IrTerm`s. As a result, `IrTypedModule` loses alias names and `CppPrinter` has to hash structural types back to `AliasDecl`s to recover C++ struct names.

### Planned Direction
Keep alias `name_t` intact on elaborated `IrTerm`s (only unfolding lazily inside `reduce_type` / `subtype` / `unify` when checking structural compatibility or field/method access, without overwriting the term's annotated type). This also aligns with nominal keying for trait implementations and simplifies C++ codegen.

---

## 31. Rename Test Inputs from `.in` to `.bpl`

**Status:** Proposed

### Motivation
Test inputs in `tests/testdata/in/*.in` still use the `.in` extension from when inputs and golden outputs lived in the same directory. Renaming them to `.bpl` gives editor syntax highlighting and lets `querier.bpl` check `!(filename.ends_with ".bpl")` without special-casing `.in`.
