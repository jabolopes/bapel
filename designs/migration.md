# Self-Hosting Migration Analysis: Next Component & Blockers

This document complements [`designs/boot.md`](boot.md) with a concrete technical assessment of the current hybrid compiler codebase, recommending the immediate next component to migrate from C++ to Bapel and cataloging all language, compiler, and standard library blockers that stand in the way of full self-hosting.

---

## 1. Current State Summary

Currently, the Bapel compiler (`bpl`) is **self-hosted across its entire middle-end and backend**, with only the ANTLR4 frontend remaining in C++:

* **Written in Bapel (`bin/`, `bapel/`)**:
  * CLI driver, Bazel workspace/BUILD generator, and module build graph ([`bin/main.bpl`](../bin/main.bpl)).
  * Module/file query engine and `workspace.bpl` package resolution ([`bin/query.bpl`](../bin/query.bpl)).
  * Core IR data model (`IrKind`, `IrType`, `IrTerm`, `IrDecl`, `IrFunction`, `IrTraitImpl`, `IrFile`, `IrModule`, `IrTypedModule`) in [`bapel/compiler/ir.bpl`](../bapel/compiler/ir.bpl) and its `ir_*.bpl` implementation files — used directly via `out/bapel/compiler/ir.h` with zero conversion bridge.
  * C++17 code generator (`CppPrinter`) in [`bapel/compiler/codegen/cpp.bpl`](../bapel/compiler/codegen/cpp.bpl) and `bapel/compiler/codegen/cpp_*.bpl`.
  * Complete type system (context, bindings, kind inference, well-formedness, type reduction, coinductive subtyping, unifier, trait constraint solver, bidirectional inferencer, and read-only verifier) in [`bapel/compiler/ts.bpl`](../bapel/compiler/ts.bpl) and `bapel/compiler/ts/*.bpl`. The legacy C++ `ts/` directory (~2,895 lines) has been completely retired.
  * Module compiler passes (`rewrite_recursive_types`, `typecheck_module` / `ModuleChecker`, `CompModuleFinder`, `decl_utils`, and `querier`/`resolver` IR logic) in [`bapel/compiler/comp.bpl`](../bapel/compiler/comp.bpl) and `bapel/compiler/comp/*.bpl`.
  * Standard library wrappers (`String`, `StringView`, `Vector`, `Deque`, `Optional`, `Map`, `Set`, `UnorderedMap`, `UnorderedSet`, `SharedPtr`, `UniquePtr`, `Ifstream`, `Ofstream`, `IStringStream`, `OStringStream`, `fs`, `os`, `args`).
* **Remaining in C++ (`cpp_parser/`, `ast/`, `comp/`, `bin/ir_*.h`)**:
  * ANTLR4 lexer/parser and AST data structures ([`cpp_parser/`](../cpp_parser), [`ast/`](../ast)).
  * AST → Core IR desugaring ([`comp/desugar.h`](../comp/desugar.h)) and thin ANTLR-calling shells in [`comp/querier.h`](../comp/querier.h), [`comp/resolver.h`](../comp/resolver.h), [`comp/normalizer.h`](../comp/normalizer.h), and [`comp/session.h`](../comp/session.h).
  * Thin C++ IR helper/formatting wrappers ([`bin/ir_*.h`](../bin), aliasing `bapel/compiler/ir.h`, primarily used by C++ golden tests).

---

## 2. Next Component to Migrate

### ANTLR Bapel Backend (`bapel.compiler.parser`) *(Planned)*

With the entire middle-end (`bapel.compiler.ir`, `bapel.compiler.ts`, `bapel.compiler.comp`) and backend (`bapel.compiler.codegen.cpp`) now self-hosted and bootstrapped, the only remaining C++ compiler subsystem is the ANTLR4 frontend (`cpp_parser/`, `ast/`, `comp/desugar.h`).

* Rather than replacing [`cpp_parser/bapel.g4`](../cpp_parser/bapel.g4) with a hand-written parser, the planned path is a **Bapel backend/target for ANTLR4** (see [`designs/features.md`](features.md) Section 17) that generates Bapel `.bpl` lexer/parser code directly from `.g4` grammars.
* This keeps `bapel.g4` as the declarative single source of truth while retiring `cpp_parser/`, `ast/`, `comp/desugar.h`, and `-lantlr4-runtime`.

---

## 3. Blockers Preventing Self-Hosting in Bapel

The blockers fall into three categories: **hard compiler/codegen blockers** (cannot compile recursive compiler AST/IR types without fixing these), **language ergonomics gaps**, and **standard library gaps**.

### 3.1 Hard Compiler & Codegen Blockers

#### 1. Recursive `type` Declarations *(Resolved for Self-Recursive Types)*
* Self-recursive types (including regular generic self-recursive types like `Tree ['a]`) are now implemented via `MuType` in Core IR (`bin/ir_base.h`, `bin/ir_type.h`, `bin/ir_substitute_type.h`), self-recursive desugaring (`comp/rewrite_recursive_types.h`), coinductive subtyping/unification (`ts/subtype.h`, `ts/unify.h`), and targeted forward declarations in `CppPrinter` (`bin/codegen_impl.h`). See [`designs/recursive-types.md`](recursive-types.md).
* Mutually recursive types (SCC & Bekić's theorem) are deferred to [`designs/features.md`](features.md) — not a hard blocker since helper structs can be inlined or parameterized over the recursive type.

#### 2. Anonymous Structs Inside `variant` Tags & Function Parameters *(Resolved)*
* `record_anonymous_types_from_module` in [`bin/codegen_impl.h`](../bin/codegen_impl.h) now lifts anonymous `StructType`s from `AliasDecl` bodies (including `variant` arms and nested `struct` fields), `TermDecl`s, `TraitDecl`s, `IrFunction` args/returns, and `IrTraitImpl` methods, handling `MuType` `'self` substitution, generic free `VarType` parameterization, `topo_sort_alias_decls` ordering, and `InjectionTerm` struct construction. Verified by `tests/testdata/in/anonymous_structs.in` and `tests/testdata/in/recursive_types.in`.

#### 3. String & Rune Literal Escaping and Comment-in-String Quirks
* **Unescaped literal storage**: In [`cpp_parser/ast_builder.h`](../cpp_parser/ast_builder.h) (`parse_string_literal` and `parse_rune_literal`), outer quotes are stripped without interpreting escape sequences (`\n`, `\"`, `\\`, `\t`), relying on [`bin/codegen_impl.h`](../bin/codegen_impl.h) (`ConstTerm`) emitting raw characters back between quotes (`"\"" << *lit.str_val << "\""`).
  * In Bapel code, this means `"a\nb".size` or character-by-character lexing sees literal backslash + `n` if constructed or round-tripped inconsistently, and escaping quotes inside Bapel string processing is fragile.
* **Parser comment bug workaround**: [`bin/main.bpl`](../bin/main.bpl) notes `// Safe construction of "//:" to avoid parser comment bugs` where `"//"` inside string literals interacted with comment handling or tooling.
* **Fix required**: Properly unescape string/rune literals at parse time into actual bytes in memory, and properly re-escape them when emitting C++ string/char literals in `CppPrinter`.

---

### 3.2 Language Ergonomics & Type System Blockers

While you can technically work around these, they will cause severe friction when writing 5,000+ lines of compiler passes (`IrTerm` has 16 cases; `IrType` has 11 cases):

#### 4. `match` Wildcard (`_`) Arms & Exhaustiveness Checks *(Resolved for Variant Matching)*
* Wildcard `_ =>` arms, duplicate-tag rejection, unreachable-arm rejection, exhaustiveness checking, and expected type propagation are now implemented across `cpp_parser/bapel.g4`, `cpp_parser/ast_builder.h`, `ast/ast_expr.h`, `bin/ir_term.h`, `ts/inferencer.h`, `ts/typecheck.h`, and `bin/codegen_impl.h`. See [`designs/pattern-matching.md`](pattern-matching.md).
* Non-variant literal matching and nested destructuring are deferred to [`designs/features.md`](features.md).

#### 5. Operators (`==`, `!=`, `<`) Only Support Primitives and `String`
* Trait-based operator overloading (`Eq`, `Ord`) is not yet implemented ([`designs/traits.md`](traits.md)).
* Comparing `IrKind`, `IrType`, `ModuleID`, or lexer `TokenKind` tags requires manual equality functions (`equals_type`, `equals_kind`), and custom structs/variants cannot be used directly with `Vector::sort`, `Vector::dedup`, or as keys in `UnorderedMap` without C++ `operator==` / `operator<` / `std::hash` support.

#### 6. Loops Lack `break` and `continue` (and Range/Collection Iteration)
* [`cpp_parser/bapel.g4`](../cpp_parser/bapel.g4) only provides `for <condition> { ... }` (desugared to `core::for` $\rightarrow$ C++ `while`).
* Because there is no `break`, `continue`, or `for elem in vec`, [`bin/main.bpl`](../bin/main.bpl) and [`bin/query.bpl`](../bin/query.bpl) have to write almost every traversal as an explicit index-passing tail-recursive function (`fn step(..., index: i64)`). Adding `break`/`continue` (or iterator/slice helpers) will substantially simplify lexers, parsers, and graph passes.

#### 7. Polymorphic Lambdas Not Yet Finished
* Noted as a `TODO` in [`program.bpl`](../program.bpl) and [`ideas.txt`](../ideas.txt). While top-level generic functions work well, local generic closures inside compiler passes are not yet fully supported.

---

### 3.3 Standard Library (`bapel.stl` / `bapel.core`) Gaps *(Resolved)*

The following stdlib essentials have been implemented in [`bapel/stl.bpl`](../bapel/stl.bpl) and [`bapel/core_impl.h`](../bapel/core_impl.h):

| Capability | Status | Implementation |
| :--- | :--- | :--- |
| **`String` in-place building, indexing & slicing (`append`, `push_back`, `reserve`, `at`, `substr`)** | Done | [`bapel/stl_string.h`](../bapel/stl_string.h), [`bapel/stl.bpl`](../bapel/stl.bpl) |
| **`OStringStream` (`mk`, `write`, `write_char`, `str`)** | Done | [`bapel/stl_sstream.h`](../bapel/stl_sstream.h), [`bapel/stl.bpl`](../bapel/stl.bpl) |
| **Number parsing (`parse_i64` for decimal & `0x` hex)** | Done | [`bapel/stl_string.h`](../bapel/stl_string.h) |
| **Deterministic `Map ['k, 'v]`, `Set ['a]`, and `UnorderedSet ['a]`** | Done | [`bapel/stl_map.h`](../bapel/stl_map.h), [`bapel/stl_set.h`](../bapel/stl_set.h), [`bapel/stl_unordered_set.h`](../bapel/stl_unordered_set.h), [`bapel/stl.bpl`](../bapel/stl.bpl) |
| **Zero-copy `SharedPtr::get` & `UniquePtr::get` returning `&'a`** | Done | [`bapel/stl_memory.h`](../bapel/stl_memory.h), [`bapel/stl.bpl`](../bapel/stl.bpl) |
| **Filesystem helpers (`fs::read_file`, `fs::write_file`, `fs::lexically_normal`)** | Done *(with TODO to eventually remove)* | [`bapel/stl_filesystem.h`](../bapel/stl_filesystem.h) |
| **`stderr` output (`core::eprint`)** | Done | [`bapel/core_impl.h`](../bapel/core_impl.h) |

*(Remaining optional pure-Bapel utility: deterministic 64-bit string hashing, e.g., FNV-1a / rolling hash, to be written in Bapel when porting `CppPrinter`.)*

---

## 4. Recommended Execution Sequence

To unblock self-hosting with minimal risk and keep `make test` and `make bpl` green at every commit:

1. **Expand `bapel.stl` & `bapel.core`** *(Completed)*:
   * Added `String` methods (`append`, `push_back`, `reserve`, `at`, `substr`), `parse_i64`, `OStringStream`, `Map ['k, 'v]`, `Set ['a]`, `UnorderedSet ['a]`, zero-copy `SharedPtr::get` / `UniquePtr::get`, `fs` helpers, and `core::eprint`.
2. **Unblock Recursive ADTs in Seed Compiler (C++)** *(Completed)*:
   * ~~Implement self-recursive types (`MuType`) and targeted forward declarations in `CppPrinter`~~ *(Completed — see [`designs/recursive-types.md`](recursive-types.md))*.
   * ~~Lift anonymous structs from `AliasDecl` bodies (`variant` tags / nested structs) and function parameters~~ *(Completed)*.
   * ~~Add wildcard `_ =>` arm support to `match` expressions~~ *(Completed — see [`designs/pattern-matching.md`](pattern-matching.md))*.
   * ~~Support inherent `impl` blocks on `AliasDecl` types (non-recursive & recursive)~~ *(Completed)*.
   * Promote seed compiler (`make test && make bpl && make bootstrap`).
3. **Phase 1 + 2: Port `bapel.compiler.ir` & `bapel.compiler.codegen.cpp`** *(Completed)*:
   * ~~Define `IrKind`, `IrType`, `IrTerm`, `IrDecl`, `IrFunction`, `IrTraitImpl`, `IrFile`, `IrModule`, and `IrTypedModule` in Bapel (`bapel/compiler/ir*.bpl`)~~ *(Completed — compiles as a whole module & passes `clang++ -std=c++17 -fsyntax-only` with 0 errors)*.
   * ~~Implement Whole-Module Compilation (`IrModule` $\rightarrow$ `ModuleChecker` $\rightarrow$ `IrTypedModule` $\rightarrow$ C++17, equal-weight base and `.bpl` `impls` files, per-file import scoping, signature-only `ImplDecl`, and `comp::Session` caching)~~ *(Completed — see [`designs/modules.md`](modules.md))*.
   * ~~Emit named C++ variant helpers (`Tag`, `tag()`, `is(Tag)`, `BAPEL_VARIANT_ARM` in `bapel/core_variant.h`) for named `variant` aliases in `CppPrinter`, rewrite the legacy C++ IR (`bin/ir_*.h`) to match, and swap in the Bapel-generated `bapel/compiler/ir.h` directly (retiring duplicate hand-written C++ IR definitions with no conversion bridge — see [`designs/variants.md`](variants.md))~~ *(Completed & bootstrapped)*.
   * ~~Port `CppPrinter` to `bapel.compiler.codegen.cpp` operating directly on `bapel.compiler.ir`, retire the legacy C++ `CppPrinter` from `bin/codegen_impl.h`, verify 100% pass on `CppPrinterTest.GoldenFiles` and `CppPrinterTest.IsValidCpp`, and bootstrap~~ *(Completed & bootstrapped)*.
4. **Phase 3: Port Read-Only Type Verifier (`bapel.compiler.ts`)** *(Completed)*:
   * ~~Port [`ts/typecheck.h`](../ts/typecheck.h), [`ts/subtype.h`](../ts/subtype.h), [`ts/infer_kind.h`](../ts/infer_kind.h), [`ts/wellformed.h`](../ts/wellformed.h), [`ts/reduce_type.h`](../ts/reduce_type.h), [`ts/bind.h`](../ts/bind.h), and [`ts/context.h`](../ts/context.h) into `bapel.compiler.ts` (`bapel/compiler/ts.bpl` + `bapel/compiler/ts/*.bpl`) operating directly on `bapel.compiler.ir`, wire into `ts/typecheck.h`, verify 100% pass on all 23 test suites, and bootstrap~~ *(Completed & bootstrapped)*.
5. **Phase 4: Port Module Compiler Passes (`bapel.compiler.comp`)** *(In Progress)*:
   * ~~Port [`comp/rewrite_recursive_types.h`](../comp/rewrite_recursive_types.h) to `bapel.compiler.comp` (`bapel/compiler/comp/rewrite_recursive_types.bpl`), retire C++ `SelfRecursiveRewriter`, and bootstrap~~ *(Completed & bootstrapped)*.
   * ~~Port [`comp/typecheck_module.h`](../comp/typecheck_module.h) (`ModuleChecker`) to `bapel.compiler.comp` (`bapel/compiler/comp/typecheck_module.bpl` + `decl_utils.bpl`), retire ~420 lines of C++ `ModuleChecker`, and bootstrap~~ *(Completed & bootstrapped)*.
   * ~~Retire the entire legacy C++ `ts/` directory (~2,895 lines across 15 files)~~ *(Completed)*.
   * ~~Port [`comp/module_finder.h`](../comp/module_finder.h) to `bapel.compiler.comp` (`bapel/compiler/comp/module_finder.bpl`) and bootstrap~~ *(Completed & bootstrapped)*.
   * Remaining: Port [`comp/querier.h`](../comp/querier.h), [`comp/resolver.h`](../comp/resolver.h), [`comp/normalizer.h`](../comp/normalizer.h), and [`comp/session.h`](../comp/session.h) (keeping only the thin ANTLR FFI boundary until Phase 6).
6. **Phase 5: Port Bidirectional Inferencer & Unification Solver (`bapel.compiler.ts`)** *(Completed)*:
   * ~~Port `ts/inferencer.h`, `ts/unify.h`, `ts/solver.h`, and `ts/predicative.h` into `bapel.compiler.ts` (`bapel/compiler/ts/{inferencer,unify,solver,reduce_type}.bpl`), retire ~850 lines of legacy C++ inferencer code, verify all tests, and bootstrap~~ *(Completed & bootstrapped)*.
7. **Phase 6: ANTLR Bapel Backend (`bapel.compiler.parser`)** *(Planned — see [`designs/features.md`](features.md))*:
   * Implement a Bapel backend/target for ANTLR4 so [`cpp_parser/bapel.g4`](../cpp_parser/bapel.g4) remains the declarative source of truth while generating Bapel lexer/parser code directly into `bapel.compiler.parser`, retiring [`cpp_parser/`](../cpp_parser), [`ast/`](../ast), [`comp/desugar.h`](../comp/desugar.h), and `-lantlr4-runtime`.
