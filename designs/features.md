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

## 8. Eliminate `codegen::topo_sort_decls` via In-Order `__anonym_*` Insertion

**Status:** Deferred

### Motivation
`IrTypedModule.decls` is already topologically sorted by `ModuleChecker`. The only reason `bin/codegen_impl.h` still runs `codegen::topo_sort_decls` / `codegen::topo_sort_alias_decls` is that `record_anonymous_types_from_unit` appends newly-lifted `__anonym_<hash>` structs to the end of `unit->decls`, requiring a second sort (which also reverses independent zero-in-degree declarations due to its LIFO stack).

### Planned Fix
Insert each newly-lifted `__anonym_<hash>` `AliasDecl` immediately before the declaration that uses it during the single pass over `unit->decls` (and before `functions` / `trait_impls` for anonymous structs lifted from function/method signatures). This preserves `IrTypedModule`'s exact declaration order and removes `codegen::topo_sort_decls` and `codegen::topo_sort_alias_decls` completely.

---

## 9. `DefID`-Based Name Resolution & Strict Direct-Import Scoping

**Status:** Deferred

### Motivation
Currently, `ModuleChecker` computes `reachable_imports(file.imports)` (the transitive closure of imported modules) and loads all transitive `import_decls` into `file_ctx[F]`. Because Bapel uses flat string names in `ts::Context`, a file `F` that imports `bapel.stl` (which depends on `bapel.core`) can currently reference `bapel.core` symbols by name even without directly importing `bapel.core`.

### Planned Design Direction
Separate **Name Resolution** from **Typechecking** (as in Go and Rust):
1. **Per-file Lexical Scope (`string` $\to$ `DefID`):** Contains only local variables, module-local declarations, and **direct** `file.imports`. Source identifiers are resolved exclusively here and rewritten to canonical `DefID`s `(ModuleID, Name)`.
2. **Global Definition Store (`DefID` $\to$ `Definition`):** Holds all local, direct, and transitive definitions in `IrTypedModule`. Typechecking looks up resolved `DefID`s here, so transitive types referenced by exported APIs typecheck cleanly without leaking into a file's lexical name scope.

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

## 14. Multiple Inherent `impl` Blocks for the Same Type Across Module Files

**Status:** Deferred

### Motivation
In large multi-file modules (such as `bapel.compiler.codegen.cpp` with `CppPrinter` split across `cpp_printer.bpl`, `cpp_type.bpl`, `cpp_term.bpl`, and `cpp_decl.bpl`), it is natural to define inherent `impl T { ... }` blocks for the same type `T` across multiple implementation files of the same module. Currently, each `impl T` emits its own `namespace inherents { struct T { ... }; }` in C++, causing a C++ redefinition error if `impl T` appears more than once.

### Planned Direction & Challenges
1. **Merging inherent `impl` blocks:** Group all inherent `IrTraitImpl` blocks targeting the same `(type_params, type_name)` within a module into a single C++ `inherents::T` struct (checking for duplicate method names across blocks).
2. **Declaration ordering / mutual recursion:** Because inherent `impl` methods are currently emitted inline in the header (`.h` / `_private.h`), methods split across files may call each other or private module functions. Either emit forward declarations for all methods inside `struct inherents::T` with out-of-line definitions (in `.cc` for non-generic methods or after all declarations in the header for generic methods), or topologically sort / split method declarations from definitions.


---

## 15. In-Place Field Assignment (`s.field <- val` and `(*p).field <- val`)

**Status:** Deferred (currently worked around using `Ptr::set (p, set (*p) { field = val })`).

### Problem

While `Ptr::get` already returns `A&` (so `(*p).field.method(...)` mutates `p->field` in place without copying), the assignment operator `<-` currently only accepts a plain variable identifier on the left-hand side (`x <- val`), not a field projection (`s.field <- val` or `(*p).field <- val`).

As a result, updating a single field of a struct through a pointer (e.g. `idgen`, `last_term`, `position` in `CppPrinter`, or `evar_gen` in `UnificationState`) requires `Ptr::set (&((*self).field), val)` or copying the entire struct via `Ptr::set (p, set (*p) { field = val })` (~73 `Ptr::set` sites across `bapel/compiler/`). In `UnificationState::new_evar`, the struct-copy workaround accidentally deep-copied the entire `solutions: Map i64 IrType` on every `new_evar` call, causing an $O(N^2)$ performance regression.

### Proposed Design

- Extend the assignment grammar and typechecker to accept field projections on the LHS (`s.field <- val` and `(*p).field <- val`), lowering directly to `s.field = val` / `(*p).field = val` in C++.
- Once supported, replace `Ptr::set (p, set (*p) { ... })` updates in `bapel/compiler/codegen/cpp_*.bpl` with direct field assignments.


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

## 18. `Result ['t, 'e]` Type & `?` Error Propagation Operator

**Status:** Implemented (Phase 1 & Stage 2 compiler migration complete; see [`designs/errors.md`](errors.md) and §26 for future extensions).

### Problem

Across `bapel/compiler/` (10.7k LOC), there are ~840 occurrences of `Optional::` / `has_value` / `get_value`. Because Bapel has no `Result ['t, 'e]` type or `?` early-return operator, every fallible function returns a tuple `(Optional String, T)` (or `(Optional String, T1, T2)`), every call site manually checks `if r.0.has_value () { return r; }`, and error paths have to construct dummy `empty_typed` / `dummy_term` values just to satisfy the tuple return type.

### Proposed Design

- Add a standard `Result ['t, 'e] = variant { ok 't, err 'e }` type in `bapel.core` / `bapel.stl`.
- Add postfix `?` propagation for `Result` (and optionally `Optional`) that unwraps `ok v` or early-returns `err e` from the enclosing function.

---

## 19. Native Loops with `break`, `continue`, `return`, and Collection Iteration (`for x in vec`)

**Status:** Partially implemented (native `for`, `break`, `continue`, `return` are implemented; `for x in vec` collection iteration remains proposed).

### Problem

Because `for cond { body }` currently desugars to a lambda (`core::for(cond, fn () { body })`), `return` cannot be used inside a loop, and there is no `break` or `continue`. Across `bapel/compiler/`, this forces ~76 guarded loops (`for i < n && !done` / `&& !(err.has_value ())`) with nested `if / else` blocks, plus hundreds of manual index loops (`let n: i64 = v.size (); let i: i64 = 0; for i < n { let x: T = v.get i; ... i <- i + 1; }`).

### Proposed Design

- Lower `for` loops natively to C++ `while` / `for` statements instead of `core::for` lambdas, enabling `break`, `continue`, and early `return` inside loops.
- Add `for elem in collection { ... }` (backed by a simple `Iterable` / index protocol) to eliminate manual index boilerplate.

---

## 20. Bidirectional Type-Argument Inference on Constructors & `let` Bindings

**Status:** Implemented (expected-type propagation for `let`, returns, struct fields, and call arguments is done; default `i64` fallback for unconstrained integer literals like `let i = 0;` remains future work).

### Problem

Across `bapel/compiler/`, there are ~198 `Vector::mk [T] ()` / `Map::mk [K, V] ()` / `Set::mk [T] ()` calls (plus `Optional::none [T] ()`, `SharedPtr::make_shared [T] (...)`) where type arguments must be repeated on both the `let` annotation and the constructor:
```bpl
let fields: Vector (NamedType IrType) = Vector::mk [NamedType IrType] ();
let err: Optional String = Optional::none [String] ();
```

### Proposed Design

- Propagate expected types from `let` annotations, function return types, struct fields, and call arguments into polymorphic constructor calls so `Vector::mk ()` and `Optional::none ()` infer their type arguments automatically.
- Improve `let x = expr;` inference so redundant LHS annotations can be omitted when the RHS type is already known.

---

## 21. String Interpolation & `String` / `StringView` Ergonomics

**Status:** Proposed.

### Problem

Across `bapel/compiler/`, there are ~585 occurrences of `String::from_view` / `.append` / `.view ()`. Building an error message or emitting formatted text requires 5–10 lines of imperative mutation because string literals are `StringView`, `String::append` only accepts `StringView`, and temporary `String` values must be bound to a `let` before calling `.view ()`.

### Proposed Design

- Add string interpolation (e.g., `f"method \"{id}\" has type {act_type}"`) or a `Display`/`ToString` trait + `+` concatenation for `String` / `StringView`.
- Allow `String::append` (or a formatting helper) to accept both `String` and `StringView` without explicit `.view ()` conversions.

---

## 22. Simplify Core IR Loops to `loop_t` (`while (true)`)

**Status:** Implemented.

### Problem

Core IR currently represents `for cond { body }` as `for_t { cond, body }`, which lowers to C++ `while (cond) { body }`. Because `cond` is evaluated on every iteration inside C++'s `while (...)` expression position, statement-like subexpressions (such as `?`, `match`, or blocks) cannot be hoisted out of `cond` without changing evaluation semantics.

### Proposed Design

- Replace `for_t { cond, body }` in Core IR with a simpler unconditional `loop_t IrTerm` (lowered to `while (true) { body }` in C++), matching Rust's HIR design.
- Desugar `for cond { body }` into:
  ```bpl
  loop {
    if cond { body } else { break }
  }
  ```
- **Benefits:**
  - Eliminates special-case condition handling in `cpp_hoist.bpl` so `?`, `match`, `if`, and blocks work inside `for` conditions automatically.
  - Simplifies typechecking (`cond` is checked as `bool` by the normal `if` rule).
  - Directly supports infinite loops (`for { ... }`) in surface syntax if desired.
- Optionally, `cpp_term.bpl` can pattern-match the simple case (`loop { if simple_cond { body } else { break } }`) back to `while (simple_cond) { body }` to keep generated C++ concise.

---

## 23. Operator & Expression Precedence Golden Tests

**Status:** Proposed.

### Problem

As new expression forms (such as postfix `?`) are added to `cpp_parser/bapel.g4`, it is easy to introduce subtle precedence surprises between binary operators, unary `!`/`-`, juxtaposition function application (`foo x`), type application (`f [T]`), dereference/address-of (`*x`, `&x`), projection (`x.y`), and postfix operators.

### Proposed Design

- Add a dedicated parser golden test (e.g., `tests/testdata/in/precedence.in`) that lists representative expressions across all precedence tiers side-by-side with their fully parenthesized parsed output, serving as both a human-readable precedence reference and a regression test for `bapel.g4`.

---

## 24. Auto-Generated Inherent Constructor Methods for Variant Tags

**Status:** Implemented (non-anonymous-struct variant tags; anonymous-struct payloads deferred until §16).

### Problem

Constructing variant values currently requires repeating the full variant type at every site:
```bpl
variant { (Result i64 String) ok = 42 }
variant { ErrorCode not_found = () }
```
This forces types like `Result` to manually write boilerplate `ok`/`err` constructor methods in an `impl` block.

### Proposed Design

- For every named `variant` type alias (e.g. `type Result ['t, 'e] = variant { ok 't, err 'e }`, `type ErrorCode = variant { ok (), not_found (), ... }`), automatically generate inherent constructor methods for each tag (`Result::ok`, `Result::err`, `ErrorCode::not_found`, etc.).
- Allow explicit user-defined inherent methods with the same name to override (or reject with a clear duplicate-method diagnostic).
- Combines naturally with Section 20 (bidirectional constructor type-argument inference) so `Result::ok 42` works without explicit `[i64, String]`.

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





