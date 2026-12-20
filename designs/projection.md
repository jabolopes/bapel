# Design: Unified Projection (`.`) for Associated Functions & Variant Constructors

## 1. Motivation

Bapel is **module-based**, not namespace-based. C++ is namespace-based, and Bapel supports `::` in identifiers for C++ FFI interoperability (`std::vector`, `fs::read_file`, etc.).

Today, pure Bapel code also uses `::` for two non-FFI constructs:
- **Associated / static functions on types:** `Vec::mk reg`, `Optional::none ()`, `IrType::new_var v`
- **Variant constructors:** `Color::red ()`, `MyOption::some x`

Meanwhile, Bapel already uses `.` for module paths (`bapel.compiler.ir`), struct fields (`s.field`), tuple elements (`t.0`), and instance method calls (`v.push x`).

Adopting `.` for associated functions and variant constructors:
1. **Unifies member access** under a single operator (`.`), matching Go (`ast.SelectorExpr`), Swift (`UnresolvedDotExpr`), Zig (`field_access`), and Java/C#/Kotlin (JLS §6.5.2).
2. **Reserves `::` strictly for C++ FFI** (and generated C++ code).
3. **Composes cleanly with future module-qualified access (#5)** (`ir.IrType.new_var v`, `collections.Vec.mk reg`) instead of mixing `.` and `::`.

---

## 2. Syntax

| Construct | Before (`::`) | After (`.`) |
|---|---|---|
| Associated function | `Vec::mk reg` | `Vec.mk reg` |
| Associated function + type args | `Vec::mk ['m, IrType 'm] reg` | `Vec.mk ['m, IrType 'm] reg` |
| Static call on method | `IrType::substitute_var (t, ...)` | `IrType.substitute_var (t, ...)` |
| Variant constructor | `Color::red ()` | `Color.red ()` |
| Variant constructor + type args | `MyOption::none [i64] ()` | `MyOption.none [i64] ()` |
| Built-in pointer helpers | `Ptr::mk x`, `RegionPtr::unset ()` | `Ptr.mk x`, `RegionPtr.unset ()` |
| Instance method (unchanged) | `v.push x` | `v.push x` |
| Field / tuple projection (unchanged) | `s.field`, `p.0` | `s.field`, `p.0` |
| C++ FFI (unchanged) | `std::move`, `fs::read_file` | `std::move`, `fs::read_file` |

---

## 3. Grammar & Parsing (`cpp_parser/bapel.g4`)

No grammar changes are required:
- `Type.member` already parses as `projectionExpr` (`projectionExpr DOT IDENTIFIER`), producing `ast_projection (ast_var "Type", "member")`.
- `Type.member [T1, T2]` already parses as `typeApplicativeExpr` (`primaryExpr typeApplicativeArgs`), because `projectionExpr` is a `primaryExpr`.
- `Type.member [T1, T2] arg` parses as `ast_app_term (ast_app_type (ast_projection (ast_var "Type", "member"), [T1, T2]), arg)`.

---

## 4. Architectural Fix: Single-Pass Lowering & Name Resolution

### 4.1 Why the Current Pipeline Is Too Late
Today, the Normalize phase runs `ast_desugar` per-file *before* imports are loaded, and `resolve_names` per-module *after* `IrTerm` has already been built:
```
AstSourceFile ─(ast_desugar, per-file)─► IrFile ─(merge + imports)─► IrModule ─(resolve_names)─► IrModule
```
Because `ast_desugar` has no symbol table, it blindly lowers `ast_var "Vec"` to `IrTerm::var_t "Vec"`, misclassifying a type name as a term variable. By the time `resolve_names` runs, it is too late — `IrTerm` already violates the invariant that `var_t` is strictly a term and `projection` is strictly a value projection.

### 4.2 Target Compiler Pipeline
```
Source (.bpl)
  │
  ▼
1. PARSE  (cpp_parser/)
  ├── Lex & Parse (ANTLR4 bapel.g4)
  └── AST Construction (ast_builder.h)
  │
  │  ──► AstSourceFile  (AstExpr: purely syntactic ast_var, ast_projection, ast_for_in, ast_fmt, ...)
  ▼
2. NORMALIZE  (bapel/compiler/comp/, bapel/compiler/ast_desugar.bpl)
  ├── Module Assembly (querier.bpl)                   [merge base + impl AstSourceFiles, load imported exports]
  │    ──► AstModule  (unresolved AST + module/import symbol table)
  └── Lower & Resolve (single pass: ast_desugar.bpl + resolve_names.bpl)
       ├── Expand decls (impls, variant ctors, clean imports)
       ├── Desugar AST → IR (for-in, format, try ?, region)
       └── Resolve names & disambiguate `.` (value vs. type/variant vs. future module)
  │
  │  ──► IrModule  (IrTerm: var_t is ALWAYS a resolved term, projection is ALWAYS a value projection)
  ▼
3. INFER  (bapel/compiler/ts/)
  ├── Decl & Context Setup (typecheck_module.bpl)
  ├── Bidirectional Type Inference (inferencer.bpl)
  ├── Unification (unify.bpl)
  └── Zonking / Solving (solver.bpl)
  │
  │  ──► IrTerm  (fully elaborated & type-annotated)
  ▼
4. TYPECHECK  (bapel/compiler/ts/)
  ├── Well-Formedness & Kinds (wellformed.bpl, infer_kind.bpl)
  ├── Trusted Kernel Check (typecheck.bpl)
  └── Subtyping & Bounds (subtype.bpl, rename_context.bpl)
  │
  │  ──► IrTypedModule  (verified, ready for codegen)
  ▼
5. CODEGEN  (bapel/compiler/codegen/)
  ├── Anonymous Type Hoisting (cpp_anonymous_types.bpl)
  ├── Header Emission (.h)  (cpp_decl.bpl, cpp_type.bpl)
  └── Source Emission (.cc) (cpp_term.bpl, cpp_decl.bpl)
  │
  │  ──► C++20 (.h / .cc) ──► Bazel / clang++
```

### 4.3 Why Single-Pass (Instead of Mutating `AstExpr`)
Doing desugaring and name resolution in a **single pass** (`AstModule` → `IrModule`):
- Keeps `AstExpr` purely syntactic (no resolution metadata fields on `ast_var` / `ast_projection`).
- Avoids a second full-tree walk and allocation pass over `IrTerm`.
- Preserves strict namespace separation in the IR:
  - `IrTerm::var_t` is **always** a resolved term (`IrSymbol` with `module_id` and `is_public`).
  - `IrType::name_t` is **always** a resolved type.
  - `IrTerm::projection` is **always** a value projection.
- Requires **zero changes** to `inferencer.bpl`, `typecheck.bpl`, or `cpp_term.bpl`.

### 4.4 Disambiguation Rule for `ast_projection (ast_var base, label)`
During AST → IR lowering with the module/import symbol table:
1. **Term-first precedence:** If `base` is a bound local or module term variable, lower to `IrTerm::projection (var_t (resolved base), label)` (field access or instance method).
2. **Type / variant member:** Otherwise, if `"{base}::{label}"` is a known term symbol in scope (inherent `impl` method, trait method, or generated variant constructor), lower directly to `IrTerm::var_t (resolved "{base}::{label}")` with its exact `module_id` and `is_public`.
3. **Future module-qualified paths (#5):** Extends naturally left-to-right over `ast_projection` chains (`mod.Type.member` → longest matching module prefix → type member → trailing value projections).

---

## 5. Edge Cases & Interactions

- **Explicit type arguments (`MyOption.none [i64] ()`):** `ast_app_type (ast_projection (ast_var "MyOption", "none"), i64)` lowers its callee to `var_t (resolved "MyOption::none")`, which `infer_app_type` instantiates directly.
- **Shadowing (value vs. type):** Local/term bindings take precedence over type names (matching Bapel's `snake_case` vs. `PascalCase` convention).
- **Built-in `Ptr` / `RegionPtr` / `RegionMutPtr`:** Their methods (`Ptr::mk`, `RegionPtr::unset`, etc.) are already registered in the module symbol table from `bapel.core` / `bapel.region`, so `Ptr.mk` and `RegionPtr.unset` resolve identically.
- **C++ FFI boundary:** `::` remains valid in identifier tokens for `@bpl` FFI declarations and C++ calls.
- **Regions & lifetimes:** Parsed `AstSourceFile`s live in `session_reg` (`'s`), the lowered `IrModule` is allocated in `mod_reg` (`'m`), and `NameResolver`'s lookup maps / local-scope stacks live in a temporary scratch region (`region tmp : Global`) freed immediately after lowering (keeping `Global` at 0 B and reducing `mod_reg` allocations by eliminating the post-desugar `IrModule` rebuild).
- **Desugar-emitted symbols:** Synthetic `var_t` calls produced during desugaring (`for-in`, `format`, `try ?`, e.g., `Ptr::mk`) pass through the same `NameResolver` lookup so they receive their `module_id` and `is_public` automatically.
- **`NormalizeTest` golden tests:** Update `tests/normalize_test.cc` to exercise the full `AstModule` → `IrModule` normalize pass so golden files capture the resolved `IrModule` output directly.

---

## 6. Phased Implementation Plan

1. **Phase 1 — Architectural fix: Single-pass AST → IR lowering with name resolution (no syntax changes):**
   - Assemble `AstModule` (merging base + impl `AstSourceFile`s and loading imported module exports) before lowering `AstExpr` → `IrTerm`.
   - Combine `ast_desugar.bpl` and `resolve_names.bpl` into a single lowering pass (`AstModule` → `IrModule`) so `IrTerm` is only ever constructed with resolved `IrSymbol`s.
   - Update `tests/normalize_test.cc` and its golden files to test and capture the `IrModule` output of the normalize phase.
   - Verify `make test && make bench` and bootstrap `bpl`.
2. **Phase 2 — Verify the `var_t` invariant:**
   - Audit `inferencer.bpl`, `typecheck.bpl`, and `context.bpl` to confirm `var_t` only ever holds term identifiers and only triggers term lookups in `Context` (no non-term lookups or unresolved-identifier workarounds during semantic analysis).
   - Remove any dead fallback code or `"__unresolved"` handling that is no longer reachable, and verify `make test`.
3. **Phase 3 — Support `.` for associated functions & variant constructors alongside `::`:**
   - Add the `ast_projection (ast_var base, label)` → `var_t (resolved "{base}::{label}")` disambiguation rule in the single-pass lowering.
   - Add tests in `tests/testdata/in/` covering associated functions, explicit type arguments, and variant constructors with `.`.
   - Verify `make test && make bench` and bootstrap `bpl`.
4. **Phase 4 — Migrate the codebase:**
   - Mechanically migrate `bapel/`, `bin/`, and `tests/testdata/in/` from `Type::member` to `Type.member` (keeping `::` only for C++ FFI).
   - Verify `make test && make bench` and bootstrap.
5. **Phase 5 — Cleanup & docs:**
   - Decide whether to keep `::` as an alias for Bapel types or restrict `::` strictly to FFI symbols.
   - Update `designs/traits.md`, `designs/variants.md`, and convert `designs/projection.md` to a reference spec.
