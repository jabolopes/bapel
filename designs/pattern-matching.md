# Pattern Matching, Binders & Identity in Bapel

This document describes both how `match` expressions currently work in Bapel and
the unified design for binders, identity (`T` vs. `&T`), and destructuring
patterns.

*(Additional deferred pattern-matching extensions—literal/primitive matching,
or-patterns, and guards—are tracked in [`designs/features.md`](features.md).)*

---

## 1. Current Surface Syntax (`match`)

`match` matches a `variant` value against tag arms and an optional trailing
wildcard (`_`) arm:

```bapel
pub type Color = variant {
  red (),
  green (),
  blue ()
}

pub fn is_red(c: Color) -> bool {
  match c {
    red _ => true,
    _ => false
  }
}
```

* **Tag arm (`<tag> <pat> => <expr>`):** Matches a specific variant tag and
  binds its payload to `<pat>` (a variable `x`, by-ref `&x`, wildcard `_`,
  tuple `(a, &b)`, or struct `{ x, &y }`) in `<expr>`.
* **Wildcard arm (`_ => <expr>`):** Matches any remaining variant tags without
  binding a variable. At most one `_` arm is allowed and it must be the last
  arm. A trailing `_` arm is allowed even when all tags are already covered
  (providing a forward-compatible fallback if new tags are added later).

---

## 2. Current Grammar, AST & Core IR

* **Grammar ([`cpp_parser/bapel.g4`](../cpp_parser/bapel.g4#L168-L171)):**
  ```antlr
  matchTerm: MATCH expression LBRACE matchArms (COMMA?) RBRACE;
  matchArms: matchArm (COMMA matchArm)*;
  matchArm: id IDENTIFIER FAT_ARROW expression
          | IDENTIFIER FAT_ARROW expression
          ;
  ```
  Keeping `_` as `IDENTIFIER` avoids lexer conflicts with `_` used as a variable
  or parameter name. `visitMatchArm`
  ([`cpp_parser/ast_builder.h`](../cpp_parser/ast_builder.h)) validates that a
  single-identifier arm is `"_"` and sets `tag = "_"`, `arg = ""`.
* **AST & Core IR ([`bapel/compiler/ast_expr.bpl`](../bapel/compiler/ast_expr.bpl), [`bapel/compiler/ir_term.bpl`](../bapel/compiler/ir_term.bpl)):**
  * `MatchArm` represents a wildcard arm with `tag == "_"` and `arg == ""`, and
    a discarded payload with `arg == "_"`.
  * `IrTermData::match_t` holds `term` (the scrutinee) and `arms: Vec 'm (MatchArm 'm 'e)`.

---

## 3. Current Type Inference & Verification

### 3.1 Inference ([`bapel/compiler/ts/inferencer.bpl`](../bapel/compiler/ts/inferencer.bpl#L719) — `infer_match`)
1. Infers the scrutinee and reduces/unfolds it (including `mu_t` unfolding) to
   a `variant_t`.
2. Iterates through arms tracking seen tags, remaining uncovered tags, and
   `has_wildcard`:
   * Rejects any arm appearing after `_`.
   * For `_`: sets `has_wildcard = true` and `arm.index = Optional::none ()`
     (no variable bound).
   * For tag arms: resolves `arm.tag` in the variant's tags, rejects invalid or
     duplicate tags, records `arm.index`, and binds `arm.arg` (if not `"_"`) to
     the tag's payload type.
   * Propagates the expected result type so polymorphic literals like `_ => 0`
     infer their type from the enclosing return type or `let` annotation.
3. If `!has_wildcard` and tags remain uncovered, reports a non-exhaustive match
   error.

### 3.2 Trusted Kernel Verification ([`bapel/compiler/ts/typecheck.bpl`](../bapel/compiler/ts/typecheck.bpl#L436) — `typecheck_match`)
Independently verifies the elaborated `match_t`:
* Rejects arms after `_`, duplicate tags, and non-exhaustive matches without
  `_`.
* Verifies wildcard arms have no `arm.index`.
* Verifies non-wildcard arms in `O(1)` using `arm.index`.
* Verifies every arm body subtypes `match_type` and `match_type <: term.typ`.

---

## 4. Current C++17 Code Generation ([`bapel/compiler/codegen/cpp/term.bpl`](../bapel/compiler/codegen/cpp/term.bpl))

`print_match_term` lowers `match_t` to an `if / else if / else` chain on
`<v>.index()`:
* Because `normalize` materializes rvalue scrutinees into a local `let __match_N = ...;`
  before lowering, the scrutinee in Core IR is always an lvalue and binds as
  `auto &<v> = <scrutinee>;`.
* For each arm:
  * If `arm.by_ref`: `auto <arg> = &std::get<<idx>>(<v>);` (binds `&Payload`).
  * Otherwise: `auto <arg> = std::get<<idx>>(<v>);` (binds `Payload` by value).
* Skips binding `<arg>` when `arm.arg == "_"`.
* Lowers `_ =>` to `else { <body>; }`.

---

## 5. Test Coverage

* **Positive golden tests:**
  * [`tests/testdata/parser/pattern_match.bpl`](../tests/testdata/parser/pattern_match.bpl) / [`tests/testdata/typecheck/pattern_match.out`](../tests/testdata/typecheck/pattern_match.out)
  * [`tests/testdata/parser/variants.bpl`](../tests/testdata/parser/variants.bpl) / [`tests/testdata/typecheck/variants.out`](../tests/testdata/typecheck/variants.out)
* **Negative tests:**
  * [`tests/testdata/typecheck/bad_pattern_match_unreachable.out`](../tests/testdata/typecheck/bad_pattern_match_unreachable.out) (arm after `_ =>`)
  * [`tests/testdata/typecheck/bad_pattern_match_duplicate.out`](../tests/testdata/typecheck/bad_pattern_match_duplicate.out) (duplicate tag arm)
  * [`tests/testdata/typecheck/bad_pattern_match_non_exhaustive.out`](../tests/testdata/typecheck/bad_pattern_match_non_exhaustive.out) (missing tag without `_ =>`)

---

## 6. Vision: Binders, Identity & Destructuring Patterns

### 6.1 Identity Model (`T` vs. `&T`)

Bapel distinguishes **new identity** from **existing identity** uniformly across
all constructs:

* **No `&` (`T`) — new identity:** creates a local value; mutating it never
  affects an object elsewhere.
* **With `&` (`&T` / `&x`) — existing identity:** borrows an existing location
  in memory; mutating it mutates the original object elsewhere and ties its
  lifetime to that object's region.

| Construct | New identity (local mutation only) | Existing identity (mutates original) |
| :--- | :--- | :--- |
| **Function call** | `foo(x)` (`fn foo(p: T)`) | `foo(&x)` (`fn foo(p: &T)`) |
| **`let`** | `let x = y;` | `let &x = y;` (or `let x = &y;`) |
| **Destructuring** | `let (a, b) = pair;` | `let (a, &b) = pair;` |
| **`match`** | `match opt { some x => ... }` | `match opt { some &x => ... }` |
| **`for` loop** | `for x in vec { ... }` | `for &x in vec { ... }` |

**Design rules:**
* In Bapel patterns, `&x` **always** means "bind `x` as a pointer (`by_ref`)"
  (C++ `auto&` mental model, not Rust's dereference pattern).
* Function calls keep `&` explicit at the call site (`foo(&x)`) rather than
  using implicit C++ `T&` pass-by-reference, preserving mutation visibility,
  region clarity, and avoiding C++ `const T&` / `T&&` complexity.

### 6.2 Underlying Concepts: `Bind` + Place vs. Value

All term-level binders (`let_t`, `match_t`, `lambda`, `type_abs`, `region_t`,
plus `IrFunction` and future `for` loops) combine two orthogonal concepts:
1. **`Bind`**: introduces a name in a lexical scope.
2. **Place vs. Value** (lvalue vs. rvalue):
   * A **Place** is an existing identity in memory (`var_t`, `projection` of a
     place, `Ptr::get` deref of a place).
   * A **Value** is a new/computed value (`1 + 2`, `make_pair ()`, or a copy
     loaded from a place).

Promote `is_pure_lvalue_path` from `bapel/compiler/codegen/cpp_term.bpl` into a
shared `IrTerm::is_place` method in `bapel/compiler/ir_term.bpl`, used
consistently by desugaring, typechecking (validating `&expr` and `lhs <- rhs`),
region checking, and C++ codegen.

### 6.3 Desugaring Patterns

* **`let (a, &b) = expr;`:**
  * **When `expr.is_place ()` is true** (existing place, e.g., `pair` or
    `s.pair`): bind a pointer to avoid copying `expr`:
    ```bapel
    let __p = &pair;
    let a = __p.0;
    let b = &(__p.1);
    ```
  * **When `expr.is_place ()` is false** (temporary, e.g., `make_pair ()`):
    materialize into a local slot for the rest of the block:
    ```bapel
    let __tmp = make_pair ();
    let a = __tmp.0;
    let b = &(__tmp.1);
    ```
* **Functions & lambdas (`fn foo((a, &b): ...)` / `|(a, &b)| ...`):**
  * The parameter **type** controls the calling convention (`T` = passed by
    value, `&T` = passed by pointer).
  * Parameter patterns desugar into the same `let` sequence at the top of the
    function/lambda body.

### 6.4 Implementation Status

* **Completed:**
  * `AstPattern` (`pat_var` with `by_ref`, `pat_tuple`, `pat_struct`) in `let`,
    `for-in`, and `match` arms, desugared in `bapel/compiler/normalize/desugar.bpl`
    with `is_pure_lvalue_ir` preserving reference identity.
  * `MatchArm.by_ref: bool` in `bapel/compiler/ir/term.bpl`, inferred and
    typechecked in `bapel/compiler/ts/`.
  * Rvalue `match` scrutinee materialization in `normalize`, allowing
    `is_pure_lvalue_path` to be removed from `bapel/compiler/codegen/cpp/term.bpl`.
* **Remaining:**
  * Function and lambda parameter patterns (`fn foo((a, &b): ...)` / `|(a, &b)| ...`).
  * Validating `is_place` on `&expr` and `lhs <- rhs` in Bapel instead of
    deferring to `clang++`.

### 6.5 `if let` & `matches!`
* **`if let tag x = expr { then_body }` (with optional `else { else_body }`):**
  * Pure AST desugaring in `bapel/compiler/normalize/` into `match expr { tag x => { then_body }, _ => { else_body } }` (or `_ => ()` when `else` is omitted).
  * Requires no new `IrTerm` variants, typechecker rules, or C++ codegen.
* **`matches! (expr, tag)` (or `expr is tag`):**
  * Desugars to `match expr { tag _ => true, _ => false }` to eliminate 4-line tag-checking `match` boilerplate.
