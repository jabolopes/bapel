# Modules

A module is the unit of abstraction. It is a collection of source
files that share the management of a set of symbols.
                                     
A module decides which symbols exist in that module, and which are visible or
hidden to the other modules.

## Related designs

* [Module discovery](module-discovery.md)

## Source files

A module is a collection of source files.

A source file can be a base file or an implementation file.

A module must have exactly 1 base file, and it can have 0 or more implementation
files.

### Roles of base and implementation files

The base file and all `.bpl` implementation files of a module have **equal
weight**. The base file's only special role is declaring the module's identity
(`module $MODULE_ID`), listing its implementation files (`impls { ... }`), and
specifying module-level build flags (`flags { ... }`).
All declarations and definitions—`type`, `fn`, `trait`, `impl Trait for T`, and
inherent `impl T` blocks—behave identically regardless of whether they appear in
the base file or in an implementation file. Each source file (base or
implementation) still has its own `imports` section, because imported symbols
are only visible within the file that imports them.

## Module identifiers

A module identifier (`$MODULE_ID`) is a collection of identifier components
separated by `.`, e.g., `mymodule`, `main`, `bapel.core`,
`bapel.internal.utils`, etc.

A source file filename (`$MODULE_FILENAME`) is, e.g., `"myfile.bpl"`,
`"myfile.h"`, `"main.bpl"`, `"main_impl.bpl"`, `"bapel/core.bpl"`,
`"bapel/core_impl.h"`, etc.

## `module` clause

A base file must begin with the `module` clause on the first line.

The `module` clause is `module $MODULE_ID`, e.g., `module bapel.core`.

The `module` clause is what identifies a file as being a base file, and the
resulting module as being an actual module.

## `implements` clause

An implementation file must begin with the `implements` clause on the first
line.

The `implements` clause is `implements $MODULE_ID`, e.g., `implements bapel.core`.

The `implements` clause identifies that a file is an implementation file, and it
must be consistent with the `impls` section (see below).

## `imports` section

A source file (base and implementation) can have at most one `imports` section
with 1 or more module identifiers (`$MODULE_ID`), e.g.:

    imports {
      core
      vec
    }

The module identifiers in the `imports` section must be distinct and must be
lexicographically sorted. Otherwise, it is an error.

The module names given in the `imports` section are "imported" into the current
file. What "import" means is that the symbols exported by the directly imported
modules are made visible to the current file, to be used. Imports are
**direct-only**: if file `F` imports module `B` and `B` imports module `A`,
symbols from `A` are not in scope in `F` unless `F` also imports `A`.

Importing some other module does not mean to copy its module text into the
current module.

## `impls` section

A base file can have at most one `impls` section with 1 or more relative
filenames (`$RELATIVE_FILENAME`, relative to the base file's directory), e.g.:

    impls {
      "myfile1.bpl"
      "myfile2.h"
    }

An implementation file cannot have an `impls` section.

The `impls` section and the `implements` clauses must be consistent, i.e., the
base file must declare all its implementation files and all the implementation
files must declare the same `$MODULE_ID`. Otherwise, it is an error.

TODO: Does the `impls` section need to be sorted? See
https://github.com/jabolopes/bapel/issues/7.

## `flags` section

A base file can have at most one `flags` section specifying module-level build
or linker flags (e.g., C++ compiler/linker options passed to the build system).
An implementation file cannot have a `flags` section, because build flags apply
to the module as a whole.

## Symbol management

A module manages symbols. All files belonging to the same module (its base file
and all its implementation files) share the module's symbols directly.

Symbols visible within a source file:
* can be imported from other modules (visible only within the file that imports
  them).
* can be declared in the module (in the base file or any implementation file).
* can be defined in the module (in the base file or any implementation file).
* can be both declared & defined in the module.

Symbols can also be exported (`pub`).

## Symbol frequency

* A symbol can be imported from other modules at most once per source file.
* Across the entire module (base file + all implementation files), a symbol can
  be declared at most once and defined at most once.
* A trait implementation (`impl Trait for T`) can be defined at most once per
  `(Trait, T)` pair in `T`'s module.
* An inherent method (`T::method`) can be defined at most once per `(T, method)`
  pair in `T`'s module.

## Symbol shadowing

Shadowing follows the scope hierarchy: **inner block / function scope**
(parameters and `let` bindings) **> current module** (base and implementation
files) **> imported modules**.

In particular, symbols imported from other modules can be shadowed by symbols
declared or defined in the current module. The reason for this is to avoid the
following problem: let's say our module M imports some module C, and module C
happened to add a new function that module M already defined. Without shadowing,
module M would no longer compile. In other words, any module should be allowed
to add new symbols without breaking other modules that depend on it.

## All declared terms must be defined

All terms declared by a module must be defined within that module. In other
words, given a base file and 0 or more implementation files that belong to the
same module, all declared terms must also be defined in that module.

For example, if module `A` has:

    x: () -> ()

then there must be a definition of `x` in `A`'s base file or one of its
implementation files. A definition could be for example:

    fn x() -> () { ... }

Allowing a term's declaration and definition to live in separate files within
the same module aligns with the equal-weight module model, gives programmers
flexibility in how they organize code, and enables patterns such as
platform-specific implementation files (e.g., `*_linux.bpl`, `*_macos.bpl`,
once conditional file selection in `impls` is supported in the future).

## Type abstraction

A module can export a type (declaration), e.g.:

    pub type T

A module can also export a type (declaration) and have a hidden type definition,
e.g.:

    pub type T

    type T = (i8, i8)

In both cases, the type `T` is exported but its internal representation is
hidden from any modules that import it, but still visible to implementation
files in the same module where it is declared / defined.

A module can also export a type definition, e.g.:

    pub type T = (i8, i8)

In this case, type `T` is a tuple of `i8`s and it is exported. Type `T`'s
internal representation is made visible to any modules that import it.

The options above differ because the first 2 options hide the type's internal
representation, whereas the last option makes the internal representation
visible. This is how to employ abstraction.

A type declaration and its type definition must always be consistent (matching
kinds), and a type may have at most one declaration and at most one definition
across the module. They may appear in any order (including in separate files of
the same module).

## Term abstraction

A module exports a term with `pub fn`:

    pub fn f() -> () { () }

Only the term's type signature is exposed in the module's public interface
(`.h`); non-template function bodies live in `.cc` to preserve encapsulation and
incremental builds. (Generic/template functions emit their bodies in `.h` as
required by C++ template instantiation.)

Standalone `decl` declarations (e.g., `pub decl f: () -> ()`) are also supported
for C++ `@bpl` FFI declarations, self-contained typechecking tests without
imports, or separating a declaration from its definition across files. When both
a declaration and a definition exist, there may be at most one of each across
the module, in any order, with matching types.

## Traits and `impl` blocks

A module can declare and export traits (`pub trait Size { ... }`) and define
trait implementations (`impl Size for T { ... }`) and inherent implementations
(`impl T { ... }`) for any type defined in the same module (see
[`designs/traits.md`](traits.md)). When another module imports this module, all
exported traits, trait implementations for exported types, and inherent methods
for exported types are visible to the importing module.

# Imports

A source file can import from other modules by importing their module identifier.

For example, module `core` has:

    pub type T1

    pub type T2 = (i8, i8)

    pub fn f() -> () { () }

    pub trait Size {
      fn size(s: &Self) -> i64
    }

    impl Size for T2 {
      fn size(t: &Self) -> i64 { 2 }
    }

    impl T2 {
      fn first(t: &Self) -> i8 { (*t).0 }
    }

The type `T1` is exported but its internal representation is hidden.

The type `T2` is exported as well as its internal representation.

The term `f` is exported with its type signature.

The trait `Size`, the trait implementation `impl Size for T2`, and the inherent
method `T2::first` are also exported because `Size` and `T2` are exported.

For example, base file `main.bpl` has:

    imports {
      core
    }

This is normalized to:

    importDecls {
      /* core:... */ pub type T1
      /* core:... */ pub type T2 = (i8, i8)
      /* core:... */ pub trait Size { fn size(s: Ptr Self) -> i64 }
      /* core:... */ pub f: () -> ()
      /* core:... */ impl Size for T2 { fn size(t: Ptr Self) -> i64 }
      /* core:... */ impl T2 { fn first(t: Ptr Self) -> i8 }
    }

As a result, base file `main.bpl` can:
* use type `T1` in an abstracted way, without referring to its internal
  representation.
* use type `T2` including its internal representation, e.g., construct and
  destruct the tuple type.
* use term `f` via its exported type signature.
* use trait `Size` (e.g., as a generic bound `'t: Size` or via `Size::size`),
  call `t.size()` / `Size::size (&t)` on `T2`, and call inherent method
  `t.first()` / `T2::first (&t)`.

## Implicit declarations

All functions defined in a module are also declared, either explicitly or
implicitly.

An explicit declaration is when the source program contains a standalone
declaration (e.g., `decl f: () -> ()`).

An implicit declaration is a `TermDecl` that is automatically inserted when a
function (`fn f() -> () { () }`) is defined without an explicit `decl`. (Type
definitions like `type T2 = (i8, i8)` are already declarations in `decls` and do
not need a separate implicit `NameDecl`.)

For example, `main.bpl` has:

    type T1 = (i8, i8)

    decl f1: () -> ()
    fn f1() -> () { () }

    fn f2() -> () { () }

This is normalized so that `decls` contains:

    type T1 = (i8, i8)
    f1: () -> ()
    f2: () -> ()

The result is:
* term `f1` was already explicitly declared, so it has no implicit declaration.
* term `f2` was not explicitly declared, so an implicit declaration `f2: () -> ()`
  is inserted.

Implicit declarations obey the rule that symbols are declared / defined at most
once across the module.

The main purpose of implicit declarations is to allow functions to call each
other in any order (including mutually recursive functions and functions defined
in different files of the same module) without requiring explicit forward
declarations.

All declarations (types, traits, and implicit/explicit term declarations) are
automatically topologically sorted based on their dependencies.

Symbols imported from other modules are considered explicit declarations.

---

# Normalized `IrModule` Format

For `NormalizeTest`, a normalized module (output of parser + desugar +
per-file name resolution, **before** typechecking) is already **flat**.
During normalization, `resolve_names` resolves every identifier in each source
file against that file's lexical scope (**local > current module > directly
imported modules**) and stamps each reference with an `IrSymbol`
(`module_id`, `name`, `is_internal`). Once name resolution completes, per-file
import boundaries are no longer needed and all files are merged into a single
flat `IrModule`:

```text
module my_module

imports {
  bapel.core "bapel/core.bpl"
  bapel.stl "bapel/stl.bpl"
}

impls {
  "path/to/my_module_impl.bpl"
  "path/to/my_module_ffi.h"
}

flags {
  ...
}

importDecls {
  /* bapel.core:1 */ pub type Ptr :: * -> *
  /* bapel.stl:40 */ impl String { fn len(s: Ptr Self) -> i64 }
  /* bapel.stl:85 */ impl Size for String { fn size(s: Ptr Self) -> i64 }
  ...
}

ffiDecls {
  /* path/to/my_module_ffi.h:1 */ pub ffi_helper: () -> ()
}

decls {
  /* path/to/my_module.bpl:10 */ pub type Foo = struct{x: i64}
  /* path/to/my_module_impl.bpl:6 */ pub foo_fn: Foo -> i64
}

traitImpls {
  /* path/to/my_module_impl.bpl:12 */ impl Foo { ... }
  /* path/to/my_module_impl.bpl:18 */ impl Size for Foo { ... }
}

functions {
  /* path/to/my_module_impl.bpl:6 */ pub fn foo_fn(f: Foo) -> i64 { ... }
}
```

Key properties:
* **Per-file name resolution before flattening:** Each source file (`base` or
  `impl`) resolves its own identifiers against its own direct `imports` before
  merging into `IrModule`. Sibling files in the same module may therefore
  import different modules that export the same symbol name without colliding.
* **Flat module representation:** `IrModule` holds merged `importDecls`,
  `ffiDecls`, `decls`, `traitImpls`, and `functions` (in deterministic file
  order: `base` first, then `impls` in listed order).
* **Cached module-level imports:** `importDecls` (types, functions, traits,
  and signature-only `ImplDecl`s for trait/inherent `impl` blocks) is loaded
  once per unique `ModuleID` across all files in the module, including
  transitive dependencies needed to typecheck exported APIs (which are
  available by resolved `IrSymbol` without leaking into any file's lexical
  scope).
* **All module resolution happens in the normalizer:** Module discovery
  (`workspace.bpl`, `ModuleFinder`, `Querier`) and name resolution
  (`resolve_names`) complete entirely during normalization. Downstream stages
  (typechecking, codegen) operate purely on `IrModule` / `IrTypedModule`.
* **Workspace-relative filenames:** While the source `impls` section uses paths
  relative to the base file's directory, all filenames in `IrModule` (resolved
  `imports` and `impls`) are resolved paths (workspace-root-relative within
  the same workspace).

---

# Typechecked `IrTypedModule` Format

`ModuleChecker` validates the flat `IrModule` in a single whole-module
`Context` keyed by `(module_id, name)`, elaborating all inferred types, type
applications, method resolutions, and variant tag indices into `IrTypedModule`.
It has the same flat sections as `IrModule` (`imports`, `impls`, `flags`,
`importDecls`, `ffiDecls`, `decls`, `traitImpls`, `functions`), with
topologically sorted `decls` and fully elaborated, typed bodies:

```text
module my_module

imports {
  bapel.core "bapel/core.bpl"
  bapel.stl "bapel/stl.bpl"
}

impls {
  "path/to/my_module_impl.bpl"
  "path/to/my_module_ffi.h"
}

flags {
  ...
}

importDecls {
  /* bapel.core:1 */ pub type Ptr :: * -> *
  /* bapel.stl:40 */ impl String { fn len(s: Ptr Self) -> i64 }
  /* bapel.stl:85 */ impl Size for String { fn size(s: Ptr Self) -> i64 }
  ...
}

ffiDecls {
  /* path/to/my_module_ffi.h:1 */ pub ffi_helper: () -> ()
}

decls {
  /* path/to/my_module.bpl:10 */ pub type Foo = struct{x: i64}
  /* path/to/my_module_impl.bpl:6 */ pub foo_fn: Foo -> i64
}

traitImpls {
  /* path/to/my_module_impl.bpl:12 */ impl Foo { ... }
  /* path/to/my_module_impl.bpl:18 */ impl Size for Foo { ... }
}

functions {
  /* path/to/my_module_impl.bpl:6 */ pub fn foo_fn(f: Foo) -> i64 { (f:Foo.x):i64 }:i64
}
```

Key properties:
* **Explicit `ffiDecls` separation:** `@bpl:` declarations from `.h` FFI files
  are collected into `ffiDecls` (separate from `.bpl` `decls`) with their
  actual header filename and line number, so downstream codegen `#include`s the
  `.h` headers without re-emitting their declarations.
* **Direct codegen input:** `CppPrinter` consumes `IrTypedModule` directly,
  emitting one `<module>.h`, `<module>_private.h`, and `<module>.cc`.
* **Empty sections omitted:** Sections with no entries are omitted.

---

# Compilation Model: Whole-Module Unit

Bapel compiles a module as a **single whole-module unit** (analogous to Go
packages and Rust crates) while preserving **per-file direct-only import
scoping**:

1. **Parse & resolve names per file (`Querier` + `resolve_names`):**
   Parse the base file, all `.bpl` implementation files, and all C++ `.h` FFI
   files listed in `impls { ... }`. Load each unique imported `ModuleID` once
   (cached). Run `resolve_names` on each `.bpl` file using only its local
   bindings, module-local declarations, and **direct** `imports`, stamping
   every symbol reference with `IrSymbol(module_id, name, is_internal)`.
   Flatten all files into a single `IrModule`.
2. **Typecheck (`ModuleChecker`: `IrModule` $\to$ `IrTypedModule`):**
   Validate and elaborate the flat `IrModule` in a single whole-module
   `Context` keyed by `(module_id, name)` (see `# Typechecking an IrModule`
   below).
3. **Emit C++20 (`CppPrinter`):**
   Generate one `<module>.h`, `<module>_private.h`, and `<module>.cc` per
   module, `#include`ing the deduplicated union of imported module headers and
   `ffi` `.h` files. All generated C++ symbols live under two top-level
   namespaces:
   * `::modules::<mod>` — public types and functions, plus `::internal`
     (private types/functions), `::traits` (trait templates and
     specializations), and `::inherents` (inherent method structs).
   * `::anonymous` — lifted anonymous struct/variant helper types
     (`::anonymous::__anonym_<hash>`).

---

# Typechecking an `IrModule`

`ModuleChecker` typechecks a flat `IrModule` and produces an `IrTypedModule`
using a single whole-module `Context` keyed by `(module_id, name)`:

1. **Build the whole-module `Context`:**
   * Start from `default_context`.
   * Register all `import_decls` (types, terms, traits, and `ImplDecl`s) keyed
     by their defining `(module_id, name)`.
   * Topologically sort all module-local declarations (`decls` + `ffi_decls`),
     verifying at most one declaration per symbol across the module, and
     register them under `(current_module_id, name)`.
   * Record all local type names (`NameDecl` and `AliasDecl`) for trait
     coherence.
   * Register all module-local `trait_impls` into the context.
2. **Validate declarations:**
   Run `is_wellformed_decl` on every module-local declaration.
3. **Infer & verify bodies:**
   * For each function `fn` in `functions`: verify at most one definition
     across the module, then run `infer_function` and `typecheck_function`,
     elaborating `fn`.
   * For each `impl` block `ti` in `trait_impls`: run `check_trait_impl`
     (verifying coherence against module-local types and elaborating all method
     bodies).
4. **Check undefined terms across the module:**
   Verify that every non-FFI `TermDecl` has a matching definition in
   `functions`.
5. **Produce `IrTypedModule`:**
   Return the elaborated `IrTypedModule` with topologically sorted `decls`,
   `ffi_decls`, `trait_impls`, and `functions`.
