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

### 6.5 Unified Refutable Conditions: `expr is <tag> [pat]` & `match { ... }`

Rather than introducing separate ad-hoc `if let` and `matches!` constructs,
Bapel unifies tag testing, conditional binding, and multi-condition dispatch
around a single composable `is` operator and scrutinee-less `match { ... }`:

#### 1. `expr is <tag> [pat]`
* **Single AST node:** `ast_is { expr, tag, pat }` where omitting `pat`
  (`expr is tag`) builds `pat = _` (`pat_var { name = "_", by_ref = false }`).
* **Precedence:** Tighter than `&&` / `||`, looser than function application
  and projections.
* **Without bindings** (`pat_has_bindings(&pat) == false`, e.g. `expr is tag`,
  `expr is tag _`, `expr is tag (_, _)`):
  * Valid in **any expression position** with type `bool`:
    ```bapel
    let is_trait = d.data is trait_decl;
    if !(opt is none) { ... }
    ```
  * Desugars in `normalize` to `match expr { tag _ => true, _ => false }`.
* **With bindings** (`pat_has_bindings(&pat) == true`, e.g. `expr is some x`,
  `expr is some &x`, `expr is pair (a, b)`, `expr is node { x, &y }`):
  * Valid only in **condition position** of `if`, `for`, and scrutinee-less
    `match { ... }`, including left-to-right `&&` chains where later operands
    may reference earlier bindings:
    ```bapel
    if e1 is some x && e2 is some y && x > y {
      use (x, y)
    }

    for it.next () is some x {
      process x
    }
    ```
  * Using `expr is tag pat` with bindings in a general expression position
    (e.g. `f (expr is some x)` or `let b = expr is some x;`) is a compile-time
    error in `normalize`.
  * Using `is` with bindings in `if ... else ...` is also rejected with a
    compile-time error directing to `match` (for multi-branch dispatch, `match`
    is more concise and avoids duplicating the `else` branch).

#### 2. Scrutinee-Less `match { ... }`
The most general form of `match` takes no scrutinee and dispatches on
arbitrary boolean / `is`-chain conditions:

```bapel
match {
  e1 is some x && e2 is some y => combine (x, y),
  e1 is some x && x > 0 => x,
  e3 == 42 => 42,
  _ => 0
}
```

* Each arm is `<cond_expr> => <body_expr>`, with an optional final `_ => <body_expr>`
  wildcard arm.
* All other conditional forms are special cases of this:
  * `if cond { T }` $\equiv$ `match { cond => T, _ => () }`
  * `for cond { body }` $\equiv$ `loop { match { cond => body, _ => break } }`
  * `match expr { ... }` is the scrutinee-bound form (with variant
    exhaustiveness checking).
* Requires **no new Core IR variants**, typechecker rules, or C++ codegen —
  everything lowers in `bapel/compiler/normalize/` to existing `match_t` and
  `ifelse` terms.

#### 3. Staged Rollout
1. **Stage 1:** Document design in `designs/pattern-matching.md` (this section).
2. **Stage 2:** Implement `expr is <tag> [pat]` + `&&`-chain lowering in `if`
   and `for` (plus golden/runtime tests), commit & bootstrap.
3. **Stage 3:** Implement scrutinee-less `match { ... }` reusing the same
   condition-chain lowering (plus tests), commit & bootstrap.
4. **Stage 4:** Cleanup pass across `bapel/compiler/`, `bin/`, and `tests/` to
   dogfood `is` and `match { ... }` on existing conditionals.
5. **Stage 5 (later):** Nested refutable patterns in `match expr { ... }`
   (e.g. `match (e1, e2) { (some x, some y) => ..., _ => ... }`).
