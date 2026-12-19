# Formatted Output & Streaming (`Writer`, `Formatter`, and Interpolation)

## Motivation

Formatting strings and writing structured output in Bapel currently suffers from two related problems:

1. **Boilerplate (ergonomics):** Constructing error messages or formatted strings across `bapel/compiler/` requires 5–10 lines of imperative `StringBuilder` calls:
   ```bpl
   let sb = StringBuilder::mk reg;
   sb.append "type ";
   sb.append name;
   sb.append " has no field \"";
   sb.append label;
   sb.append "\"";
   sb.freeze ()
   ```
2. **Intermediate allocations (performance):** Helper functions like `typ.to_string reg` allocate a temporary `String 'r` only for the caller to immediately copy its bytes into an output buffer (`StringBuilder`, `CppPrinter.out`, stdout/stderr, or a file) and discard it.

This design solves both problems together, following the **C++20 `<format>`** separation of concerns:
- **Output sink (`Writer`)** — where formatted bytes go (analogous to C++20's `output_iterator` / `format_context::out()`).
- **Per-type formatter (`Formatter`)** — how a value streams itself directly to any `Writer` (analogous to `std::formatter<T>`).
- **Compile-time format desugaring** — a single `format (w, "...")` form decomposes completely into `Writer` + `Formatter` calls in `ast_desugar.bpl` (**zero new `IrTerm` variants** and **zero runtime format-string parsing**).

---

## 1. Core Traits (`bapel.core`)

### `Writer` (Output Sink)
```bpl
pub trait Writer {
  fn write_str ['s: Region](self: &Self, s: String 's) -> ()
  fn write_char(self: &Self, c: i8) -> ()
}
```

Standard implementations:
- **`StringBuilder 'r`** (`bapel.core`): delegates to `sb.append s` / `sb.append_char c`.
- **`Stdout` / `Stderr`** (`bapel.core` or `bapel.os`): writes directly to `stdout` / `stderr` with zero heap/region allocation.
- **`CppPrinter 'm 'o`** (`bapel.compiler.codegen.cpp`): delegates directly to `self.out`.

### `Formatter` (Per-Type Formatter)
```bpl
pub trait Formatter {
  fn format ['w: Writer](self: &Self, w: &'w, spec: String Static) -> ()
}
```
- `spec` is the optional format specifier after `:` in `{expr:spec}` (or `""` for `{expr}`). Because `spec` is `String Static`, passing it performs zero allocation.
- **Unknown specs are ignored at runtime** (falling back to the type's default format).

Standard implementations in `bapel.core`:
- `String 's`: `w.write_str (*self)` (zero-copy).
- `i8`, `i16`, `i32`, `i64`: formats integer into a tiny stack buffer (e.g. `char buf[32]` via `std::to_chars`) and calls `w.write_str` — **zero heap/region allocation**. Supports `""` (decimal), `"x"`/`"X"` (hex), `"b"` (binary), `"o"` (octal).
- `f32`, `f64`: formats float via `std::to_chars` into a stack buffer and calls `w.write_str`.
- `bool`: writes `"true"` or `"false"`.
- `()`: writes `"()"`.

User-defined types implement `Formatter` once and automatically work with every `Writer`:
```bpl
impl ['m: Region] Formatter for (IrType 'm) {
  fn format ['w: Writer](self: &Self, w: &'w, spec: String Static) -> () {
    let with_pos = spec == "pos";
    ...
  }
}
```

---

## 2. Syntax (`format`)

Bapel provides a single compile-time formatting form, analogous to C++20's `std::format_to`:

```bpl
format (w, "type {typ:pos} has no field \"{label}\"")
```

- `w` is any `&W` where `W: Writer` (`&StringBuilder 'r`, `&Stdout`, `&Stderr`, `&CppPrinter 'm 'o`, etc.).
- Evaluates to `()` with **zero intermediate `String` allocations**.
- To materialize a `String 'r`:
  ```bpl
  let sb = StringBuilder::mk reg;
  format (&sb, "type {typ:pos} has no field \"{label}\"");
  sb.freeze ()
  ```
- To print to stdout/stderr:
  ```bpl
  let out = Stdout::mk ();
  format (&out, "hello {name}\n");
  ```

### Format String Rules
- `{expr}` interpolates any Bapel expression whose type implements `Formatter` (passing `spec = ""`).
- `{expr:spec}` passes `spec` as a `String Static` to `Formatter::format` (e.g., `{typ:pos}`, `{n:x}`). Unknown specs are ignored at runtime and fall back to the default format.
- `{{` and `}}` escape literal `{` and `}` characters (matching C++20 `<format>`).
- Format strings are **compile-time string literals**, parsed in the compiler front-end (`cpp_parser/` + `ast_desugar.bpl`) so every `{expr}` is typechecked at compile time with zero runtime parsing overhead.
- Dynamic formatting parameters (e.g., a runtime `indent: i64`) compose cleanly via small stack wrapper structs (`{term.indented indent}`).

---

## 3. Desugaring (`bapel/compiler/ast_desugar.bpl`)

No new `IrTerm` variants are required. `format (w, "type {typ:pos} has no field \"{label}\"")` desugars to plain blocks, `Writer::write_str`, and `Formatter::format` calls:

```bpl
{
  let __w = w;
  __w.write_str "type ";
  { let __v = typ; __v.format (__w, "pos"); }
  __w.write_str " has no field \"";
  { let __v = label; __v.format (__w, ""); }
  __w.write_str "\"";
}
```
- `let __v = expr; __v.format (__w, spec);` ensures rvalue expressions (like `{v.size ()}` or `{a + b}`) have an addressable lvalue for `self: &Self`.
- Empty literal segments (e.g. before a leading `{x}` or between `{a}{b}`) are omitted.
- Because the block ends with `;`, it evaluates to `()`.

---

## 4. Regions & C++20 Codegen

- **Zero intermediate allocations:** Streaming `format (&sb, "...")` or `format (self, "...")` (on `CppPrinter`) writes literal slices (`String Static`) and formatted values directly into the destination buffer.
- **Region soundness:** `Writer::write_str ['s: Region](self: &Self, s: String 's)` accepts strings from **any** region `'s` (including `String Static` literals and local region strings) because `write_str` only reads `s` during the call and does not retain it.
- **C++20 lowering:** Because Bapel monomorphizes trait impls into C++ templates (`traits::Writer<W>::write_str`, `traits::Formatter<T>::format<W>`), `format` compiles to direct, inlineable C++ calls with zero virtual dispatch — matching C++20 `std::format_to` performance.

---

## 5. Compiler Prerequisites to Verify

Before implementing Phase 1, verify:
1. **Method-level generic parameters with trait bounds inside traits:** Does Bapel's typechecker + C++ codegen currently support `fn format ['w: Writer](self: &Self, w: &'w, spec: String Static) -> ()` inside `trait Formatter`?
   - If yes: use `trait Formatter { fn format ['w: Writer](self: &Self, w: &'w, spec: String Static) -> () }`.
   - If method-level trait bounds need a small extension in `wellformed.bpl` / `inferencer.bpl` / `cpp_decl.bpl`, land that first (it is generally useful beyond `Formatter`).

---

## 6. Implementation Plan

1. **Phase 1 — `Writer` & `Formatter` Traits:**
   - Verify/enable method-level trait bounds (`['w: Writer]`) if needed.
   - Define `Writer`, `Formatter`, `Stdout`, `Stderr` in `bapel/core.bpl` (+ `std::to_chars`-based primitive impls in `bapel/core_impl.h`).
   - Implement `Writer` for `StringBuilder 'r`, `Stdout`, `Stderr`, and `Formatter` for `String 's`, `i8`..`i64`, `f32`, `f64`, `bool`, `()`.
   - Add golden tests (`tests/testdata/in/formatting.bpl`).
2. **Phase 2 — `format (w, "...")` Parsing & Desugaring:**
   - Parse `{expr}` / `{expr:spec}` segments (with `{{` / `}}` escaping) in `cpp_parser/` into an `ast_fmt` node.
   - Desugar `ast_fmt` in `bapel/compiler/ast_desugar.bpl`.
   - Add golden tests covering expressions inside `{...}`, `:spec`, escaped braces, custom `Formatter` types, and `StringBuilder` / `Stdout` writers.
3. **Phase 3 — Compiler Dogfooding:**
   - Implement `Writer` for `CppPrinter 'm 'o` and `Formatter` for `IrType 'm`, `IrTerm 'm`, `Pos`, etc.
   - Replace verbose `StringBuilder` chains across `bapel/compiler/` and `bin/main.bpl` with `format`.
