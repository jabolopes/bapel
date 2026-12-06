# Error Handling & Propagation (`?` Operator)

## 1. Motivation

Across the self-hosted Bapel compiler (`bapel/compiler/`, ~10.7k LOC), error handling is the single largest source of boilerplate (~840 occurrences of `Optional::`, `has_value`, `get_value`). Every fallible function currently returns a tuple `(Optional String, T)` (or `(Optional String, T1, T2)`), forcing every call site to manually check and propagate errors and construct dummy `T` values on failure paths:

```bpl
let r: (Optional String, IrTerm, Context) = infer_term (...);
if r.0.has_value () { return r; }
let term: IrTerm = r.1;
```

This document designs a first-class error type and the postfix `?` propagation operator, along with how it interacts with `for` loops.

---

## 2. Choosing the Error Type: Native `Result ['t, 'e]` vs. External Libraries

We considered two C++ library alternatives before settling on a native Bapel type:

* **`std::expected<T, E>` (C++23):** Requires bumping the C++ target to C++23 and is opaque to Bapel `match` (which only operates on `variant` types). **Rejected.**
* **`absl::Status` / `absl::StatusOr<T>`:** Rich status codes and battle-tested, but introduces a hard external dependency on Abseil into the core language runtime (which not all users want) and is also opaque to `match`. **Not for core.**

### Chosen Design: Native `Result ['t, 'e]` in `bapel.core`
```bpl
pub type Result ['t, 'e] = variant {
  ok 't,
  err 'e
}

impl ['t, 'e] (Result 't 'e) {
  fn ok(val: 't) -> Result 't 'e {
    variant { (Result 't 'e) ok = val }
  }
  fn err(e: 'e) -> Result 't 'e {
    variant { (Result 't 'e) err = e }
  }
  fn is_ok(self: &Self) -> bool {
    match *self {
      ok _ => true,
      err _ => false
    }
  }
  fn is_err(self: &Self) -> bool {
    match *self {
      ok _ => false,
      err _ => true
    }
  }
  fn unwrap_or(self: &Self, default_val: 't) -> 't {
    match *self {
      ok v => v,
      err _ => default_val
    }
  }
  fn map['u](self: &Self, f: 't -> 'u) -> Result 'u 'e {
    match *self {
      ok v => variant { (Result 'u 'e) ok = f v },
      err e => variant { (Result 'u 'e) err = e }
    }
  }
  fn map_err['f](self: &Self, f: 'e -> 'f) -> Result 't 'f {
    match *self {
      ok v => variant { (Result 't 'f) ok = v },
      err e => variant { (Result 't 'f) err = f e }
    }
  }
  fn and_then['u](self: &Self, f: 't -> Result 'u 'e) -> Result 'u 'e {
    match *self {
      ok v => f v,
      err e => variant { (Result 'u 'e) err = e }
    }
  }
}
```
* Zero external C++ dependencies; works in C++17/20/23.
* Supports Bapel `match` out of the box (`match res { ok v => ..., err e => ... }`).
* Generic over any error type `'e` (`String`, structured error variants, etc.).
* **Abseil interop later:** Once Phase 3 (`trait Try`) lands, an optional `bapel.absl` library can implement `Try` for `absl::Status` / `absl::StatusOr<T>` so Abseil users get `?` without forcing Abseil on the core language.

---

## 3. Canonical Error Codes (`trait Error` & `ErrorCode`)

`Result ['t, 'e]` itself stays **unbounded** on `'e` so generic combinators (`map`, `and_then`, `unwrap_or`) and lightweight local errors (`Result T String`, `Result T ()`, domain-specific `variant`s) are not taxed with trait bounds.

For canonical error code interoperability, `bapel.core` defines `ErrorCode` (numeric codes 0–16 matching `absl::StatusCode` / gRPC), a `trait Error`, and a bounded helper to extract the `ErrorCode` from a `Result`:

```bpl
// Canonical error codes (matching absl::StatusCode / gRPC 0–16):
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
  fn to_i32(self: &Self) -> i32 {
    match *self {
      ok _ => 0,
      cancelled _ => 1,
      unknown _ => 2,
      invalid_argument _ => 3,
      deadline_exceeded _ => 4,
      not_found _ => 5,
      already_exists _ => 6,
      permission_denied _ => 7,
      resource_exhausted _ => 8,
      failed_precondition _ => 9,
      aborted _ => 10,
      out_of_range _ => 11,
      unimplemented _ => 12,
      internal _ => 13,
      unavailable _ => 14,
      data_loss _ => 15,
      unauthenticated _ => 16
    }
  }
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

This gives the best of both worlds:
* Domain libraries define rich, exhaustive error `variant`s and implement `Error` to expose their canonical `ErrorCode`.
* Callers can obtain the `ErrorCode` directly via `res.error_code ()` on any `Result 't 'e` where `'e: Error`.
* `Result ['t, 'e]` remains unbounded for lightweight or internal uses.

---

## 4. Phased Rollout of the `?` Operator

### Bootstrap Considerations
Because the Bapel compiler is self-hosted (`bootstrap/bpl` compiles `bapel/compiler/`):
1. **Stage 1 (Add language support first, no self-use yet):** Add `Result`, `ErrorCode`, `trait Error`, and `?` support across `bapel/core.bpl`, `cpp_parser/bapel.g4`, `ast/`, `comp/`, and `bapel/compiler/` using only existing Bapel syntax. Run `make && make bootstrap && make && make test` and commit the updated `bootstrap/bpl`.
2. **Stage 2 (Adopt in compiler sources):** Only after `bootstrap/bpl` supports `?` should `bapel/compiler/` start using `?` or migrating `(Optional String, T)` return types to `Result T String`.

### Phase 1: Predefined Error Type Only
* **Syntax:** Postfix `expr?` on `applicativeExpr` (`applicativeExpr QUESTION`), so `foo x?`, `a.b ()?`, `foo x? + 1`, and `(foo x)?.bar ()` all parse naturally.
* **Typechecking:**
  * `expr` must have type `Result T E`.
  * The enclosing function's return type must be `Result U E` with the same error type `E`.
  * `expr?` evaluates to type `T`.
* **Lowering:**
  * Evaluates `expr` once; if it holds `ok v`, produces `v`; if it holds `err e`, immediately returns `err e` from the enclosing function.
  * Lowered to a `match` expression; C++ codegen's statement-hoisting pass (`cpp_hoist.bpl`) lifts it out of nested expression positions automatically.
* **Tests:**
  * Golden parser, typecheck, and C++ codegen (`CppPrinterTest.IsValidCpp`) tests covering:
    * Basic `?` propagation (`let x = f ()?;`), chained calls (`a ()?.b ()?`), and `?` inside nested expressions (struct literals, tuple elements, function arguments).
    * `?` inside `for` loops (verifying early return targets the enclosing function).
    * `Result` helper methods (`ok`, `err`, `is_ok`, `is_err`, `unwrap_or`, `map`, `map_err`, `and_then`) and `res.error_code ()` via `impl Error for Result`.
    * Negative typecheck tests: `?` on a non-`Result` expression, `?` inside a function not returning `Result`, and `?` with a mismatched error type `E`.

### Phase 2: Expand `?` to Additional Built-in Types
* Extend `?` to `Optional ['t]` (in functions returning `Optional ['u]`) and/or automatic error-type conversion.

### Phase 3: Trait-Based `?` (`trait Try`)
* Generalize `?` via a trait (similar to Rust's `Try` trait) so any user-defined type can opt into `?` propagation without compiler hardcoding:
  ```bpl
  trait Try ['t, 'e] {
    fn is_ok(self: &Self) -> bool
    fn unwrap_ok(self: Self) -> 't
    fn from_err(e: 'e) -> Self
  }
  ```

---

## 5. Interaction with `for` Loops (Resolved)

`for` loops are implemented natively in Core IR (`for_t`, `break_t`, `continue_t`) and lowered directly to C++ `while` loops rather than higher-order lambdas, so `return` and `?` inside `for` loops target the enclosing function directly.
