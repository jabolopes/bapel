# Bapel Style Guide

## 1. Region Scopes (`scope`)
- Group top-level functions by their **region arity** using `scope` blocks
  instead of repeating `['r: Region]` on every function signature:
  - 0-region functions at top level.
  - 1-region functions inside `scope ['r: Region] { ... }` (or `scope ['m: Region] { ... }`).
  - 2-region functions inside `scope ['m: Region, 'r: Region] { ... }`.
- Only place a function in a `scope` whose region parameters it actually uses
  (so callers never need explicit region type arguments for unused params).
- **Elide read-only region parameters** in `fn` and method parameter types
  whenever a parameter's region is independent of the return type and other
  parameters (e.g., write `fn isLinkFlag(flag: String) -> bool` or
  `fn vecContains(v: &Vec String, s: String) -> bool` instead of introducing
  unused `'r: Region` / `'s: Region` parameters). Only name a region explicitly
  when it ties two positions together (such as `reg: RegionHandle 'r` and
  `-> String 'r`).

## 2. Control Flow & Pattern Matching
- Prefer `for x in collection { ... }` over manual index loops.
- Prefer `if expr is tag pat { ... }` over single-arm `match`.
- Prefer scrutinee-less `match { cond => body, _ => fallback }` over deep
  `if / else if` chains.
- Prefer tuple/struct destructuring in `let`, `match`, and `for`.

## 3. Pointers & Concurrency
- Omit unnecessary parentheses around `&x` (write `&target.srcs`, not `&(target.srcs)`).
- Prefer `sync region creg : parent [caps] { ... }` and `.lock(...)` for
  shared mutable state.

## 4. Inherent Methods
- If a function operates primarily on a type, prefer defining it as an
  inherent method (`impl T { fn foo(self: &Self, ...) -> ... }`) rather than a
  free function.
- Call methods using method syntax (`x.foo (...)`, `Type.mk (...)`) rather
  than qualified free-function syntax (`Type::foo (&x, ...)`).
- Omit redundant explicit type arguments on calls and constructors whenever
  bidirectional inference can determine them (e.g. `Vec.mk reg`,
  `Mutex.mk (reg, 0)`, `print "..."` instead of `Vec.mk ['r, String 'r] reg`).
