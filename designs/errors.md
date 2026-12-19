# Error Handling in Bapel

## 1. Overview

Bapel represents recoverable errors as values using the native `Result ['t, 'e]` variant type in `bapel.core`, paired with the postfix `?` propagation operator and an optional `trait Error` / `ErrorCode` interface for canonical error codes.

- **No exceptions:** Errors are explicit in function return types (`Result T E`) and propagated with `?` or handled with `match`.
- **Zero external C++ dependencies:** `Result ['t, 'e]` is a standard Bapel `variant`, compiles to C++17+, and works directly with `match`.
- **Unbounded error types:** `Result ['t, 'e]` places no trait bounds on `'e`, so lightweight errors (`Result T String`, `Result T ()`, domain-specific `variant`s) work without ceremony.

---

## 2. `Result ['t, 'e]`

Defined in `bapel/core.bpl`:

```bpl
pub type Result ['t, 'e] = variant {
  ok 't,
  err 'e
}

impl ['t, 'e] (Result 't 'e) {
  fn ok(val: 't) -> Result 't 'e
  fn err(err_val: 'e) -> Result 't 'e
  fn is_ok(self: &Self) -> bool
  fn is_err(self: &Self) -> bool
  fn unwrap_or(self: &Self, default_val: 't) -> 't
  fn map ['u](self: &Self, func: 't -> 'u) -> Result 'u 'e
  fn map_err ['f](self: &Self, func: 'e -> 'f) -> Result 't 'f
  fn and_then ['u](self: &Self, func: 't -> Result 'u 'e) -> Result 'u 'e
}
```

### Construction & Pattern Matching

```bpl
pub fn divide(a: i64, b: i64) -> Result i64 String {
  if b == 0 {
    return Result::err [i64, String] (String::from_view "division by zero");
  }
  Result::ok [i64, String] (a / b)
}

pub fn use_divide(a: i64, b: i64) -> i64 {
  match divide (a, b) {
    ok v => v,
    err _ => 0
  }
}
```

---

## 3. Canonical Error Codes (`ErrorCode` & `trait Error`)

For interoperability across libraries, `bapel.core` provides a canonical `ErrorCode` variant (numeric codes 0–16 matching `absl::StatusCode` / gRPC), a `trait Error`, and a blanket `Error` implementation for `Result 't 'e` when `'e: Error`:

```bpl
pub type ErrorCode = variant {
  ok (),
  cancelled (),
  unknown (),
  invalid_argument (),
  deadline_exceeded (),
  not_found (),
  already_exists (),
  permission_denied (),
  resource_exhausted (),
  failed_precondition (),
  aborted (),
  out_of_range (),
  unimplemented (),
  internal (),
  unavailable (),
  data_loss (),
  unauthenticated ()
}

impl ErrorCode {
  fn to_i32(self: &Self) -> i32  // 0..16
}

pub trait Error {
  fn error_code(self: &Self) -> ErrorCode
}

impl ['t, 'e: Error] Error for (Result 't 'e) {
  fn error_code(self: &Self) -> ErrorCode {
    match *self {
      ok _ => variant { ErrorCode ok = () },
      err e => e.error_code ()
    }
  }
}
```

Domain libraries can define rich error `variant`s, implement `Error` to map them to canonical codes, and call `res.error_code ()` directly on any `Result` holding such an error.

---

## 4. The `?` Propagation Operator

### Syntax & Precedence

`?` is a postfix operator at `applicativeExpr` precedence (`applicativeExpr QUESTION`), binding tighter than binary arithmetic/comparison operators and looser than function application:

```bpl
let x: i64 = f a?;         // parses as (f a)?
let y: i64 = a.b ()? + 1;  // parses as ((a.b ())?) + 1
let z: i64 = (f a)?.g ()?; // chained propagation
let p: Pair = struct {     // nested inside expressions
  a = f x?,
  b = f (x + 1)?
};
acc <- f x?;               // assignment RHS
f x?;                      // bare statement (discards ok value)
```

### Typing Rules

For an expression `e?`:
1. `e?` must appear inside a function or lambda whose return type is `Result U E`.
2. `e` must have type `Result T E` with the same error type `E` (unified with the enclosing function's error type `E`).
3. The expression `e?` has type `T`.

Violating any of these rules is a compile-time type error.

### Semantics & Lowering

`e?` evaluates `e` once:
- If `e` is `ok v`, the expression evaluates to `v`.
- If `e` is `err err_val`, it immediately returns `Result::err [U, E] err_val` from the enclosing function or lambda.

During type inference (`bapel/compiler/ts/inferencer.bpl`), `try_t` is lowered to a `match_t`:

```bpl
match e {
  ok __try_v => __try_v,
  err __try_e => return variant { (Result U E) err = __try_e }
}
```

C++ codegen's ANF statement-hoisting pass (`bapel/compiler/codegen/cpp_hoist.bpl`) lifts `match_t` out of nested expression positions (struct/tuple literals, function arguments, assignments, etc.) automatically.

### Interaction with `for` Loops

`for` loops are native Core IR constructs (`for_t`, `break_t`, `continue_t`) lowered directly to C++ `while` loops rather than closures. As a result, `?` inside a `for` loop returns directly from the enclosing function.

---

## 5. Implementation Map

- **Core types & traits:** `bapel/core.bpl` (`Result`, `ErrorCode`, `trait Error`, `impl Error for Result`).
- **Grammar & AST:** `cpp_parser/bapel.g4` (`applicativeExpr QUESTION`), `ast/ast_expr.h` (`TryExpr`), `cpp_parser/ast_builder.h`, `comp/desugar.h`.
- **Core IR:** `bapel/compiler/ir_term.bpl` (`try_t`).
- **Type inference & lowering:** `bapel/compiler/ts/inferencer.bpl`.
- **C++ hoisting:** `bapel/compiler/codegen/cpp_hoist.bpl`.
- **Tests:** `tests/testdata/in/errors.bpl`, `tests/testdata/in/bad_try_*.bpl`.

---

## 6. Future Extensions

Planned extensions (`?` on `Optional ['t]`, automatic error conversion, and trait-based `trait Try`) are tracked in `designs/features.md` §26.
