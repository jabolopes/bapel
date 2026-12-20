# Unified Projection (`.`) Reference

Bapel uses `.` as its single member-access operator for:
- **Module paths:** `bapel.compiler.ir`
- **Field & tuple projection:** `s.field`, `p.0`
- **Instance method calls:** `v.push x`, `sb.freeze ()`
- **Associated / static functions on types:** `Vec.mk reg`, `Vec.mk ['r, i64] reg`, `IrType.substitute_var (t, ...)`
- **Variant constructors:** `Color.red ()`, `MyOption.none [i64] ()`, `MyOption.some x`
- **Built-in pointer helpers:** `Ptr.mk x`, `RegionPtr.unset ()`

`::` is reserved for C++ FFI symbols (`std::...`, `fs::...`, `parser_ffi::...`), `extern` declarations, and generated C++ code.

---

## Compiler Pipeline & Lowering

Name resolution and AST desugaring run together in a **single pass** (`AstModule` → `IrModule`) inside the `normalize` phase:

1. **Parse (`cpp_parser/parser_ffi.h`, `bapel/compiler/parser.bpl`):**
   - `parser_ffi::parse_ast_file` parses each `.bpl` file into a raw `AstSourceFile` without eager desugaring.
   - `Type.member` parses as `ast_projection (ast_var "Type", "member")`; `Type.member [T1, T2]` parses as `ast_app_type (ast_projection (ast_var "Type", "member"), [T1, T2])`.
2. **Module Assembly (`bapel/compiler/comp/querier.bpl`, `bapel/compiler/comp/normalizer.bpl`):**
   - `comp_assemble_ast_module` merges base and `.bpl` impl `AstFile`s, prepares declarations, and loads imported module exports into `AstModule`.
3. **Single-Pass Lower & Resolve (`bapel/compiler/comp/resolve_names.bpl`):**
   - `comp_lower_and_resolve` builds `ResolveEnv` per file (in a scratch `region tmp : Global`) and lowers `AstExpr` → `IrTerm` in one pass.
   - For `ast_projection (ast_var base, label)`:
     - If `base` is a term variable in scope (local, module, imported, or builtin), lowers to `IrTerm::projection (var_t (resolved base), label)`.
     - Otherwise, if `"{base}::{label}"` resolves in `ResolveEnv`, lowers directly to `IrTerm::var_t (resolved "{base}::{label}")` with its defining `module_id` and `is_public`.
   - **IR Invariant:** `IrTerm::var_t` only ever holds resolved term identifiers, `IrType::name_t` only holds resolved type identifiers, and `IrTerm::projection` is always a value projection.

---

## Test Coverage

- [`tests/testdata/in/dot_projection.bpl`](../tests/testdata/in/dot_projection.bpl): variant constructors, explicit type arguments, associated functions, static method calls, and instance methods.
- Entire `bapel/`, `bin/`, and `tests/testdata/in/` codebase dogfoods `Type.member` and `Variant.tag`.
