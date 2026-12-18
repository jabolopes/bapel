# Pattern Matching in Bapel

This document describes how `match` expressions work in Bapel.

*(Deferred pattern-matching extensions—wildcard payload bindings, literal/primitive matching, nested destructuring, or-patterns, and guards—are tracked in [`designs/features.md`](features.md).)*

---

## 1. Surface Syntax

`match` matches a `variant` value against tag arms and an optional trailing wildcard (`_`) arm:

```bapel
pub type Color = variant {
  red (),
  green (),
  blue ()
}

pub fn is_red(c: Color) -> bool {
  match c {
    red u => true,
    _ => false
  }
}
```

* **Tag arm (`<tag> <var> => <expr>`):** Matches a specific variant tag and binds its payload to `<var>` in `<expr>`.
* **Wildcard arm (`_ => <expr>`):** Matches any remaining variant tags without binding a variable. At most one `_` arm is allowed and it must be the last arm. A trailing `_` arm is allowed even when all tags are already covered (providing a forward-compatible fallback if new tags are added later).

---

## 2. Grammar, AST & Core IR

* **Grammar ([`cpp_parser/bapel.g4`](../cpp_parser/bapel.g4)):**
  ```antlr
  matchTerm: MATCH expression LBRACE matchArms (COMMA?) RBRACE;
  matchArms: matchArm (COMMA matchArm)*;
  matchArm: id IDENTIFIER FAT_ARROW expression
          | IDENTIFIER FAT_ARROW expression
          ;
  ```
  Keeping `_` as `IDENTIFIER` avoids lexer conflicts with `_` used as a variable or parameter name. `visitMatchArm` ([`cpp_parser/ast_builder.h`](../cpp_parser/ast_builder.h)) validates that a single-identifier arm is `"_"` and sets `tag = "_"`, `arg = ""`.
* **AST & Core IR ([`ast/ast_expr.h`](../ast/ast_expr.h), [`bin/ir_term.h`](../bin/ir_term.h)):**
  * Both `ast::MatchArm` and `ir::MatchArm` represent a wildcard arm with `tag == "_"` and `arg == ""` (`ir::MatchArm::is_wildcard()`).
  * `ast::MatchArm::to_string()` and `ir::IrTerm::to_string()` format wildcard arms as `_ -> <body>` and tag arms as `<tag> <arg> -> <body>`.

---

## 3. Type Inference & Verification

### 3.1 Inference (`ts/inferencer.h` — `infer_match`)
1. Infers the scrutinee and reduces/unfolds it (including `MuType` unfolding) to a `VariantType`.
2. Iterates through arms tracking `std::vector<bool> seen(tags.size(), false)`, `remaining = tags.size()`, and `has_wildcard`:
   * Rejects any arm appearing after `_`.
   * For `_`: sets `has_wildcard = true` and `arm.index = std::nullopt` (no variable bound).
   * For tag arms: resolves `arm.tag` in `tags`, rejects invalid or duplicate tags, records `arm.index`, marks `seen[idx] = true`, decrements `remaining`, and binds `arm.arg` to the tag's payload type.
   * Propagates the expected result type (`expect_arm = match_type ? &*match_type : expect_type`) so polymorphic literals like `_ => 0` infer their type from the enclosing return type or `let` annotation.
3. If `!has_wildcard && remaining > 0`, reports the missing tag as a non-exhaustive match error.

### 3.2 Trusted Kernel Verification (`ts/typecheck.h` — `typecheck_match`)
Independently verifies the elaborated `MatchTerm`:
* Rejects arms after `_`, duplicate tags, and non-exhaustive matches without `_`.
* Verifies wildcard arms have `!arm.index.has_value()`.
* Verifies non-wildcard arms in `O(1)` using `arm.index` (`0 <= *arm.index < tags.size() && tags[*arm.index].id == arm.tag`).
* Verifies every arm body subtypes `match_type` and `match_type <: *term->type`.

---

## 4. C++17 Code Generation (`bin/codegen_impl.h`)

`CppPrinter::print_match_term` lowers `MatchTerm` to a `switch` on `std::variant::index()`:
* **Tag arm:** `case <idx>: { auto &<arg> = std::get<<idx>>(<v>); <body>; }`
* **Wildcard arm:** `default: { <body>; }`

---

## 5. Test Coverage

* **Positive golden tests:**
  * [`tests/testdata/in/pattern_match.in`](../tests/testdata/in/pattern_match.in) (wildcard fallback, redundant trailing wildcard, wildcard-only match with expected type propagation for `_ => 0`, plus `CppPrinterTest.IsValidCpp`).
  * [`tests/testdata/in/variants.in`](../tests/testdata/in/variants.in) (exhaustive variant matches).
* **Negative tests:**
  * [`tests/testdata/in/bad_pattern_match_unreachable.in`](../tests/testdata/in/bad_pattern_match_unreachable.in) (arm after `_ =>`)
  * [`tests/testdata/in/bad_pattern_match_duplicate.in`](../tests/testdata/in/bad_pattern_match_duplicate.in) (duplicate tag arm)
  * [`tests/testdata/in/bad_pattern_match_non_exhaustive.in`](../tests/testdata/in/bad_pattern_match_non_exhaustive.in) (missing tag without `_ =>`)

---

## 6. Binders, Identity & Destructuring Patterns (Proposed Extension)

### 6.1 Identity Model (`T` vs. `&T`)

Bapel distinguishes **new identity** from **existing identity** uniformly across all constructs:

* **No `&` (`T`) — new identity:** creates a local value; mutating it never affects an object elsewhere.
* **With `&` (`&T` / `&x`) — existing identity:** borrows an existing location in memory; mutating it mutates the original object elsewhere and ties its lifetime to that object's region.

| Construct | New identity (local mutation only) | Existing identity (mutates original) |
| :--- | :--- | :--- |
| **Function call** | `foo(x)` (`fn foo(p: T)`) | `foo(&x)` (`fn foo(p: &T)`) |
| **`let`** | `let x = y;` | `let &x = y;` (or `let x = &y;`) |
| **Destructuring** | `let (a, b) = pair;` | `let (a, &b) = pair;` |
| **`match`** | `match opt { some x => ... }` | `match opt { some &x => ... }` |
| **`for` loop (future)** | `for x in vec { ... }` | `for &x in vec { ... }` |

**Design rule:** In Bapel patterns, `&x` **always** means "bind `x` as a pointer (`by_ref`)" (similar to C++ `auto&`, not Rust's dereference pattern). Function calls keep `&` explicit at the call site (`foo(&x)`) rather than using implicit C++ `T&` pass-by-reference, preserving mutation visibility, region clarity, and avoiding C++ `const T&` / `T&&` complexity.

### 6.2 Underlying Concepts: `Bind` + Place vs. Value

All term-level binders (`let_t`, `match_t`, `lambda`, `type_abs`, `region_t`, plus `IrFunction` and future `for` loops) combine two orthogonal concepts:
1. **`Bind`**: introduces a name in a lexical scope.
2. **Place vs. Value** (lvalue vs. rvalue):
   * A **Place** is an existing identity in memory (`var_t`, `projection` of a place, `Ptr::get` deref of a place).
   * A **Value** is a new/computed value (`1 + 2`, `make_pair ()`, or a copy loaded from a place).

Promote the existing `is_pure_lvalue_path` helper from `bapel/compiler/codegen/cpp_term.bpl` into a shared `IrTerm::is_place` method in `bapel/compiler/ir_term.bpl`, used consistently by desugaring, typechecking (validating `&expr` and `lhs <- rhs`), region checking, and C++ codegen.

### 6.3 Desugaring Patterns

* **`let (a, &b) = expr;`:**
  * **When `expr.is_place ()` is true** (existing place, e.g., `pair` or `s.pair`): take a pointer to avoid copying `expr`:
    ```bapel
    let __p = &pair;
    let a = __p.0;
    let b = &(__p.1);
    ```
  * **When `expr.is_place ()` is false** (temporary, e.g., `make_pair ()`): materialize into a local slot for the rest of the block:
    ```bapel
    let __tmp = make_pair ();
    let a = __tmp.0;
    let b = &(__tmp.1);
    ```
* **Functions & lambdas (`fn foo((a, &b): ...)` / `|(a, &b)| ...`):**
  * The parameter **type** controls the calling convention (`T` = passed by value, `&T` = passed by pointer).
  * Parameter patterns desugar into the same `let` sequence at the top of the function/lambda body.

### 6.4 Minimal IR & Codegen Changes

* **`bapel/compiler/ir_term.bpl`:**
  * `IrTermData` requires **no new variants**—`let`, `fn`, `lambda`, and `for` destructuring all desugar onto existing `let_t`, `projection`, and `&` nodes.
  * Add `by_ref: bool` to `MatchArm` (`false` = `tag x =>` copies payload, `true` = `tag &x =>` binds `&Payload` pointing into the variant). `match` is the one exception because `MatchArm` performs both tag dispatch and payload extraction, and `IrTerm` has no standalone variant-payload projection.
  * Add `IrTerm::is_place(term: &Self) -> bool`.
* **Typechecking & Region Checking:**
  * In `match_t`, bind `arm.arg` to `Payload` when `by_ref == false` and `&Payload` (inheriting the scrutinee's region) when `by_ref == true`.
  * Validate `IrTerm::is_place` on `&expr` and `lhs <- rhs` in Bapel instead of deferring to `clang++`.
* **C++ Codegen (`bapel/compiler/codegen/cpp_term.bpl`):**
  * Replace `is_pure_lvalue_path` with `IrTerm::is_place`.
  * In `print_match_term`, bind the scrutinee as non-`const` `auto &v = ...;` when any arm has `by_ref == true` and the scrutinee is a place (so `&x` arms can mutate in place), emitting `auto x = &std::get<idx>(v);` for `by_ref == true` and `auto x = std::get<idx>(v);` for `by_ref == false`.
