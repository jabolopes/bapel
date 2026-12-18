# Declarations, FFI (`extern`), Inherent `impl`s, and Codegen Ordering

This document specifies four cohesive improvements to how Bapel represents,
typechecks, and emits declarations, FFI bindings, and `impl` blocks:

1. **`extern { ... }` blocks & unified `decls`** (replacing `// @bpl:` comment
   scanning and the separate `ffiDecls` list).
2. **Harmonizing FFI methods as real inherent `impl` blocks** under
   `modules::<mod>::inherents::T`.
3. **Multiple inherent `impl` blocks & out-of-line method definitions**
   (enabling multi-file `impl T` and unrestricted mutual recursion between
   functions and methods).
4. **Eliminating redundant `topo_sort` in codegen** via in-order
   `::anonymous::__anonym_<hash>` lifting.

---

## 1. `extern { ... }` Blocks & Unified `decls`

### Motivation

Currently, FFI declarations are embedded as `// @bpl:` comments inside C++ `.h`
files listed in `impls { ... }`. This creates three special cases across the
compiler:
- `Querier` has a separate comment-scanning loop that parses individual lines
  out of `.h` files.
- `IrModule` and `IrTypedModule` maintain a separate `ffi_decls` vector
  alongside `decls`, forcing `resolve_names`, `ModuleChecker`, and `CppPrinter`
  to handle two declaration lists.
- `// @bpl:` only supports single-line `TermDecl`/`NameDecl` declarations and
  cannot cleanly express `impl` blocks or multi-line signatures.

### Design

#### Syntax

Allow top-level `extern { ... }` blocks anywhere in a `.bpl` file (base or
implementation), matching Bapel's existing block-oriented syntax (`imports { ... }`,
`impls { ... }`, `flags { ... }`). Inside `extern { ... }`, reuse the exact
existing Bapel declaration productions (`type`, `decl` / signature-only `fn`,
`trait`, and `impl`):

```bpl
extern {
  pub type Map ['r: Region, 'k, 'v]
  pub type String ['r: Region] = struct { data: 'r.Ptr i8, len: i64 }

  pub fn abort ['a]() -> 'a

  impl ['r: Region, 'k, 'v] Map 'r 'k 'v {
    fn mk(r: RegionHandle 'r) -> Map 'r 'k 'v
    fn contains(m: Ptr (Map 'r 'k 'v), k: Ptr 'k) -> bool
    fn insert(m: Ptr (Map 'r 'k 'v), k: 'k, v: 'v) -> bool
  }
}
```

Rules inside `extern { ... }`:
- `type` declarations (`NameDecl` or `AliasDecl`), signature-only `fn` (or
  `decl`) declarations, `trait` declarations, and signature-only `impl` blocks
  (inherent or trait) are allowed.
- Consistent with regular Bapel syntax, `impl` blocks do **not** take a `pub`
  keyword — their visibility is inherited from whether the target type `T` is
  `pub`.
- Function/method **bodies** are disallowed inside `extern { ... }` (they are
  implemented in C++).
- `.h` files listed in `impls { ... }` remain purely C++ headers to be
  `#include`d by the module's generated `.h` / `_private.h`; the `// @bpl:`
  comment scanner in `querier.bpl` is removed.
- All existing `// @bpl:` test fixtures (`tests/comp_session.h`,
  `tests/testdata/in/ptr.h`, `tests/testdata/in/vector.h`) are migrated to
  `extern { ... }` in their corresponding `.bpl` files.

#### IR Representation

- Add `is_extern: bool` to `IrDecl` and `IrTraitImpl` (default `false`).
- Remove `ffi_decls` from `IrModule` and `IrTypedModule`. All declarations
  (Bapel and `extern`) live in `decls`, and all `impl` blocks (Bapel and
  `extern`) live in `trait_impls`.

#### Typechecker & Codegen

- **`resolve_names`:** Treats `extern` declarations identically to normal
  module-local declarations.
- **`ModuleChecker`:**
  - Topo-sorts and registers all `decls` in one pass (no merging of
    `ffi_decls`).
  - Skips the "all declared terms must be defined" check when
    `decl.is_extern == true`.
  - Validates signatures of `extern` `impl` blocks without requiring method
    bodies.
- **`CppPrinter` & C++ `using` bridges:**
  - Skips emitting C++ type/function/`impl` definitions for items with
    `is_extern == true` (their C++ definitions come from the `#include`d `.h`
    files in `impls { ... }`).
  - **Namespace alignment (done in Phase 0):** All C++ FFI headers define their
    symbols directly in `namespace modules::<mod>` (and
    `namespace modules::<mod>::inherents` for type inherent methods), so
    `CppPrinter` needs no `using` bridges for `is_extern` items.

---

## 2. Harmonizing FFI Methods as Inherent `impl` Blocks

### Motivation

Today, FFI methods such as `Map::contains`, `Vec::push`, and `String::len` are
declared as flat `TermDecl`s whose name literally contains `::`:

```bpl
// @bpl: pub Map::contains: forall ['r: Region, 'k, 'v] (Ptr (Map 'r 'k 'v), Ptr 'k) -> bool
```

As a result:
- In `importDecls`, Bapel inherent methods appear as `impl Foo { fn bar(...) }`
  (`ImplDecl`), whereas FFI methods appear as flat functions (`pub Map::contains: ...`).
- `CppPrinter` needs special-case `is_inherent_ffi_name` logic to route them to
  `::inherents::T`.

### Design

- **Separate true inherent methods from free functions:**
  - **Type inherent methods** (convert to `extern { impl ... { ... } }`):
    `Map`, `Set`, `Vec`, `String`, `StringBuilder`, `Ptr`, `GlobalPtr`,
    `GlobalMutPtr`, `RegionPtr`, `RegionMutPtr`, `RegionHandle`, `Slice`,
    `MutSlice`.
  - **Free functions / types** (remain `extern` `fn` / `type` declarations,
    with redundant `core::` / `fs::` / `os::` / `args::` prefixes already
    dropped in Phase 0): `abort`, `print`, `eprint`, `parse_i64_raw`,
    `i*_to_i*`, `exists`, `read_file`, `write_file`, `exec`, `init`,
    `get_args`, `global_alloc`, `global_is_oom`, `fnv1a_hash_str`.
- Export FFI inherent methods in `importDecls` as standard `ImplDecl`s —
  identical to Bapel inherent `impl` blocks.
- Standardize the C++ ABI for **all** inherent methods (Bapel and FFI) on:
  ```cpp
  ::modules::<mod>::inherents::<Type>::<method>(...)
  ```
- Remove `is_inherent_ffi_name` special-casing from `CppPrinter`.
- **Parser / Typechecker prerequisite check:** Verify that `impl` blocks
  support `Region`-kinded type parameters (`impl ['r: Region, 'k, 'v] Map 'r 'k 'v`),
  method-level type/region parameters (`fn from_view ['s: Region](...)`), and
  region-pointer targets (`RegionPtr` / `RegionMutPtr`) cleanly.

---

## 3. Multiple Inherent `impl` Blocks & Out-of-Line Method Definitions

### Motivation

Currently, each inherent `impl T { ... }` emits its own C++
`struct T { static ... { body } };` inline in `.h` (or `_private.h`):
1. Splitting `impl T` across multiple `.bpl` files of the same module causes a
   C++ duplicate `struct T` redefinition error.
2. Emitting method bodies inline inside `struct T` in the header prevents
   methods from calling private module functions or methods declared later, and
   places non-generic method bodies in `.h` instead of `.cc`.

### Design

#### Typechecker (`ModuleChecker`)

- Allow multiple inherent `impl` blocks for the same type `T` across any files
  of `T`'s defining module.
- Enforce uniqueness per `(type_name, method_name)` across all inherent `impl`
  blocks for `T` (rejecting duplicate method names).
- In `importDecls`, emit the `ImplDecl` method signatures for exported types.

#### Codegen (`CppPrinter`)

1. **Group inherent `impl` blocks:**
   Before emitting C++, group all non-extern inherent `IrTraitImpl` blocks
   targeting the same `(type_params, type_name)` into a single
   `struct T` inside `namespace modules::<mod>::inherents`.
2. **Emit declarations only inside `struct T` (and `struct Trait<T>`):**
   Inside `struct T` in `.h` (or `_private.h`), emit only `static` method
   **declarations** (no bodies). Apply the same declaration/definition split to
   **trait `impl` blocks** (`impl Trait for T`) as well, so trait methods have
   the same unrestricted mutual-recursion guarantees as inherent methods.
3. **Emit definitions out-of-line:**
   - **Non-generic methods** (neither the `impl` block nor the method has type
     parameters): emit out-of-line definitions in `<module>.cc`:
     ```cpp
     RetType modules::my_mod::inherents::T::method(...) {
       ...
     }
     ```
   - **Generic methods** (template `impl` and/or template method): emit
     out-of-line template definitions at the bottom of `<module>.h` (or
     `<module>_private.h`), after all type, function, and `inherents::` /
     `traits::` declarations have been emitted. When both the `impl` block and
     the method are generic, emit C++'s double template header:
     ```cpp
     template <typename T>
     template <typename U>
     RetType modules::my_mod::inherents::Foo<T>::bar(T x, U y) {
       ...
     }
     ```

#### Benefit: Full Mutual Recursion Without Body Topo-Sorting

Because all type declarations, function prototypes, and `inherents::T` /
`traits::Trait<T>` method prototypes are emitted before any function or method
body, functions and methods can freely call each other in any order (including
mutual recursion across files) with zero topological sorting of bodies.

---

## 4. Eliminating Redundant `topo_sort` in Codegen

### Motivation

`ModuleChecker` already topologically sorts `IrTypedModule.decls`. The only
reason `CppPrinter` still runs `topo_sort_decls` is that anonymous structural
types (`::anonymous::__anonym_<hash>`) are lifted and appended to the end of
`decls`, requiring a second sort (which also reverses independent
zero-in-degree declarations).

### Design

- During the single pass over `IrTypedModule.decls`, insert each newly lifted
  `::anonymous::__anonym_<hash>` `AliasDecl` immediately **before** the
  declaration that references it, using **post-order** insertion so that if
  anonymous struct `A` contains anonymous struct `B`, `B` is emitted before
  `A`.
- Anonymous structs that only appear inside `functions` or `trait_impls`
  bodies/signatures (not in top-level `decls`) are appended to `decls` (also
  in post-order) before `functions` / `trait_impls` are emitted.
- Because `IrTypedModule.decls` is already topologically sorted by
  `ModuleChecker`, post-order insertion preserves valid C++ declaration order
  without re-sorting.
- Delete `codegen::topo_sort_decls` and `codegen::topo_sort_alias_decls` from
  `bapel/compiler/codegen/cpp_anonymous_types.bpl`.

---

## Implementation Plan

Each phase is independently testable and bootstrap-safe:

0. **Phase 0 — Clean up existing C++ FFI headers into `modules::<mod>` namespaces:**
   - Process **one module at a time**, aligning C++ symbols directly with
     `namespace modules::<mod>` (and `namespace modules::<mod>::inherents` for
     type inherent methods):
     - **`bapel.args`:** `Argc`, `Argv`, `init`, `get_args` in
       `::modules::bapel_args` (drop `args::` prefix).
     - **`bapel.fs`:** `exists`, `create_directories`, `remove`, `copy`,
       `current_path`, `set_current_path`, `extension`, `parent_path`, `stem`,
       `join`, `lexically_normal`, `read_file`, `write_file` in
       `::modules::bapel_fs` (drop `fs::` prefix).
     - **`bapel.os`:** `exec` in `::modules::bapel_os` (drop `os::` prefix).
     - **`bapel.compiler.codegen.cpp`:** `fnv1a_hash_str` in
       `::modules::bapel_compiler_codegen_cpp`.
     - **`bapel.core`:** delete `bapel/core_array.h` (track value-based arrays
       in `designs/features.md`); move `abort`, `parse_i64_raw`, `i*_to_i*`,
       `print`, `eprint` into `::modules::bapel_core` (drop `core::` prefix);
       `Ptr` + `String` + `StringBuilder` types in `::modules::bapel_core` with
       inherent methods in `::modules::bapel_core::inherents`.
     - **`bapel.region`:** memory & pointers only (`GlobalPtr`, `GlobalMutPtr`,
       `global_alloc`, `global_is_oom`, plus inherent methods for `GlobalPtr`,
       `GlobalMutPtr`, `RegionPtr`, `RegionMutPtr`, `RegionHandle`) in
       `::modules::bapel_region` / `::inherents`.
     - **`bapel.collections`:** new module for `Slice`, `MutSlice`, `Vec`,
       `Map`, `Set` in `::modules::bapel_collections` / `::inherents`.
     - **Test headers:** align `tests/comp_session.h`,
       `tests/testdata/in/ptr.h`, `tests/testdata/in/vector.h`.
   - **C++ header layering:** Extract the low-level C++ `bapel::Region` runtime
     into `bapel/region_runtime.h` (included by `core_impl.h`, `core_region.h`,
     and `collections_impl.h`) so both Bapel imports (`bapel.core` $\leftarrow$
     `bapel.region` $\leftarrow$ `bapel.collections`) and C++ `#include`s are
     acyclic.
   - **Update C++ callers:** Update direct C++ references to `::String`,
     `::Vec`, `::Map`, `::Set`, and `::inherents::String` in
     `tests/region_test.cc`, `cpp_parser/`, and `bapel/compiler/codegen/fnv1a.h`.
   - **Bootstrap-safe transition for `print_ffi_decls`:**
     1. Move C++ FFI definitions into `namespace modules::<mod>` (and
        `::inherents`), keeping a temporary 1-cycle `using modules::<mod>::...;`
        at global scope so `bootstrap/bpl`'s `print_ffi_decls` continues to
        compile.
     2. Delete `print_ffi_decls` from `cpp_decl.bpl`, build & bootstrap
        `bootstrap/bpl`.
     3. Delete the temporary global `using` lines from the C++ FFI headers.
1. **Phase 1 — Multiple inherent `impl` blocks & out-of-line method definitions (Section 3):**
   - Group inherent `impl` blocks in `CppPrinter` and emit declarations in
     `struct T` (and `struct Trait<T>`) with out-of-line definitions in `.cc`
     (non-generic) / bottom of `.h` or `_private.h` (generic, including double
     template headers).
   - Add multi-file inherent `impl` and mutual-recursion tests.
   - Bootstrap.
2. **Phase 2 — Eliminate redundant `topo_sort` in codegen (Section 4):**
   - Lift `::anonymous::__anonym_<hash>` in post-order right before its first
     user and delete `codegen::topo_sort_decls` / `topo_sort_alias_decls`.
   - Verify all golden tests and bootstrap.
3. **Phase 3 — `extern { ... }` blocks & unified `decls` (Section 1):**
   - Add `extern { ... }` to the ANTLR4 grammar, AST, IR (`is_extern` on
     `IrDecl` / `IrTraitImpl`), `resolve_names`, `ModuleChecker`, and
     `CppPrinter`.
   - Migrate all existing `// @bpl:` declarations from `.h` files (including
     `tests/comp_session.h`, `tests/testdata/in/ptr.h`,
     `tests/testdata/in/vector.h`) into `extern { ... }` blocks in `.bpl`
     files.
   - Remove the `@bpl:` scanner from `querier.bpl` and remove `ffi_decls` from
     `IrModule` / `IrTypedModule`.
   - Bootstrap.
4. **Phase 4 — Harmonize FFI methods as inherent `impl` blocks (Section 2):**
   - Verify `impl` support for `Region`-kinded params and method-level type
     params.
   - Convert true type inherent methods (`Map::*`, `Set::*`, `Vec::*`,
     `String::*`, `StringBuilder::*`, `Ptr::*`, `GlobalPtr::*`,
     `GlobalMutPtr::*`, `RegionPtr::*`, `RegionMutPtr::*`, `RegionHandle::*`,
     `Slice::*`, `MutSlice::*`) to `extern { impl ... { ... } }` blocks while
     keeping free functions (`abort`, `exists`, `exec`, `init`, `global_alloc`,
     etc.) as `extern` `fn` decls.
   - Remove `is_inherent_ffi_name` special-casing from `CppPrinter`.
   - Bootstrap.
