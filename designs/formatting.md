# Formatting in Bapel (`bapel.format`)

This document specifies how formatted output and streaming work in Bapel: the `Writer` and `Formatter` traits, the `format (w, "...")` compile-time interpolation form, standard library implementations, and region soundness.

---

## 1. Core Traits (`bapel.format`)

Formatting is defined in `bapel/format.bpl` following the C++20 `<format>` separation of concerns:

```bpl
pub trait Writer {
  fn write_str ['s: Region](self: &Self, s: String 's) -> ()
  fn write_char(self: &Self, c: i8) -> ()
}

pub trait Formatter {
  fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> ()
}
```

- **`Writer`** is any output sink that accepts UTF-8 string slices (`String 's` from any region `'s`) and individual bytes (`i8`).
- **`Formatter`** streams a value directly into any `Writer` with zero intermediate `String` allocations.
- **`spec: String Static`** is the optional format specifier after `:` in `{expr:spec}` (or `""` for `{expr}`). Unknown specs are ignored at runtime and fall back to the type's default format.

---

## 2. Syntax (`format`)

Bapel provides a single compile-time formatting form:

```bpl
format (w, "type {typ:pos} has no field \"{label}\"")
```

- `w` is any `&W` where `W: Writer` (`&StringBuilder 'r`, `&Stdout`, `&Stderr`, `&CppPrinter 'm 'o`, etc.).
- Evaluates to `()` with **zero intermediate `String` allocations** and **zero runtime format-string parsing**.
- `{expr}` interpolates any Bapel expression whose type implements `Formatter` (passing `spec = ""`).
- `{expr:spec}` passes `spec` as a `String Static` (e.g. `{n:x}`, `{p:pos}`, `{pos:comment}`).
- `{{` and `}}` escape literal `{` and `}` characters.
- Ordinary string literals (`"struct { "`) are never interpolated.
- Modules using `format (w, "...")`, `Writer`, or `Formatter` must import `bapel.format`.

### Materializing a `String 'r`

Use `StringBuilder` + `format`, or the generic `to_string` / `to_string_spec` helpers in `bapel.format`:

```bpl
// Multi-part formatted string
let sb = StringBuilder::mk reg;
format (&sb, "type {typ} has no field \"{label}\"");
let s: String 'r = sb.freeze ();

// Single Formatter value
let s1 = to_string (reg, &typ);
let s2 = to_string_spec (reg, &pos, "comment");
```

### Streaming to `stdout` / `stderr`

```bpl
let out = Stdout::mk ();
format (&out, "Point={p:pos}\n");

let err = Stderr::mk ();
format (&err, "Typecheck error in {file}:\n{msg}\n");
```

---

## 3. Desugaring

`format (w, "...")` has no dedicated Core IR node. In `cpp_parser/ast_builder.h`, bare `format (w, "<string literal>")` calls are lowered to `AstExprData::ast_fmt` (without conflicting with `Formatter::format` method calls). In `bapel/compiler/ast_desugar.bpl`, `ast_fmt` desugars directly to `Writer::write_str` and `Formatter::format`:

```bpl
{
  let __w = w;
  __w.write_str "type ";
  { let __v = typ; __v.format (__w, "pos"); }
  __w.write_str " has no field \"";
  { let __v = label; __v.format (__w, ""); }
  __w.write_str "\"";
  ()
}
```

- `let __v = expr; __v.format (__w, spec);` ensures rvalue expressions (e.g. `{p.x + p.y}`) have an addressable lvalue for `self: &Self`.
- Empty literal segments are omitted.

---

## 4. Standard Library Implementations (`bapel.format`)

### Built-in `Writer`s
| Type | Behavior |
|---|---|
| `StringBuilder 'r` | Appends directly to the region-backed buffer (`sb.append` / `sb.append_char`). |
| `Stdout` | Streams directly to `std::cout` (zero allocation). |
| `Stderr` | Streams directly to `std::cerr` (zero allocation). |

### Built-in `Formatter`s
| Type | Supported `spec`s | Implementation |
|---|---|---|
| `String 's` | `""` | `w.write_str (*self)` (zero-copy). |
| `i8`, `i16`, `i32`, `i64` | `""` (dec), `"x"` (hex), `"X"` (HEX), `"b"` (bin), `"o"` (oct) | `std::to_chars` into a stack buffer (zero heap/region allocation). |
| `f32`, `f64` | `""` | `std::to_chars` into a stack buffer (zero heap/region allocation). |
| `bool` | `""` | Writes `"true"` or `"false"`. |

### Generic Helpers (`bapel.format`)
```bpl
pub fn to_string ['r: Region, 'T: Formatter](reg: RegionHandle 'r, x: &'T) -> String 'r
pub fn to_string_spec ['r: Region, 'T: Formatter](reg: RegionHandle 'r, x: &'T, spec: String Static) -> String 'r
```

---

## 5. Custom `Formatter` & `Writer` Implementations

```bpl
pub type Point = struct { x: i64, y: i64 }

impl Formatter for Point {
  fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
    if spec == "pos" {
      format (w, "Point({self.x}, {self.y})");
    } else {
      format (w, "({self.x}, {self.y})");
    }
  }
}
```

- **Note on C++ template parameter naming:** Use uppercase `'W` (distinct from parameter `w`) until bug #35 in `designs/features.md` (C++ template parameter mangling) is fixed.
- **Dynamic formatting options:** Static flags use `{x:spec}`; dynamic parameters (such as a runtime indent level) compose via small stack wrapper structs (`{x.indented n}`).

---

## 6. Regions & C++20 Lowering

- **Region soundness:** `Writer::write_str ['s: Region](self: &Self, s: String 's)` accepts strings from any region `'s` (including `String Static` literals and local region strings) without retaining them.
- **Zero virtual dispatch:** Bapel monomorphizes trait impls into C++ templates (`traits::Writer<W>::write_str`, `traits::Formatter<T>::template format<W>`), compiling `format (w, "...")` into direct, inlineable C++ calls.
