# Collection Iteration (`for x in ...` and `for &x in ...`)

## Motivation

Iterating over collections in Bapel currently requires manual index loops:
```bpl
let n = v.size ();
let i = 0;
for i < n {
  let x = v.get i;
  ...
  i <- i + 1;
}
```
This is verbose, error-prone (easy to forget `i <- i + 1` before `continue`), and tied to indexable collections.

We want `for x in coll { ... }` and `for &x in coll { ... }` to:
1. **Decompose into existing core IR** (`block`, `let`, `loop`, `match`, `break`) — **zero new `IrTerm` variants**.
2. **Be backed by traits** so generic code works uniformly across collections.
3. **Match [`designs/pattern-matching.md`](pattern-matching.md)**'s identity model: `x` = new identity (value), `&x` = existing identity (pointer `Ptr T`).

---

## Core Traits (`bapel.core`)

```bpl
pub trait Iterator ['item] {
  fn next(self: &Self) -> Optional 'item
}

pub trait Iterable ['iter] {
  fn iter(self: &Self) -> 'iter
}

pub trait IterablePtr ['iter] {
  fn iter_ptr(self: &Self) -> 'iter
}
```

- **One `Iterator ['item]` trait** covers value iterators (`Iterator 'a`), read-only region pointer iterators (`Iterator ('r.Ptr 'a)`), and mutable region pointer iterators (`Iterator ('r.MutPtr 'a)`).
- **All collections** implement `Iterable` (yielding `'item` by value).
- **Only memory-backed collections** (`Vec`, `Slice`, `MutSlice`, etc.) implement `IterablePtr`:
  - Mutable collections (`Vec 'r 'a`, `MutSlice 'r 'a`) yield `'r.MutPtr 'a`.
  - Read-only collections (`Slice 'r 'a`) yield `'r.Ptr 'a`.
  - Value-only or immutable-key collections (`Range`, `BitSet`, `Set`, `Map`) intentionally do **not** implement `IterablePtr`, so `for &x in r` is rejected at compile time.

*(Once Bapel supports associated types such as `type Iter`, `Iterable` and `IterablePtr` will not need the `'iter` parameter either.)*

---

## Regions & Lifetimes

- **Zero-allocation stack iterators**: `VecIter ['r: Region, 'a]` and `VecPtrIter ['r: Region, 'a]` are small stack structs (`struct { vec: Vec 'r 'a, idx: i64 }`) parameterized by `'r`, so iterating performs zero heap/region allocations and the iterator itself cannot escape `'r`.
- **Region-sound element pointers**: Because `VecPtrIter::next` returns `Optional ('r.MutPtr 'a)` (and `SlicePtrIter::next` returns `Optional ('r.Ptr 'a)`), the existing region escape checker automatically rejects returning or storing `x` outside `'r`.
- **Known limitation (iterator invalidation)**: Pushing to a `Vec` while iterating it with `for &x in v` can reallocate the backing buffer and invalidate `x` (until exclusivity/borrow checking from `designs/features.md` #27 lands).
- **Implicit `bapel.core` dependency**: Desugared `match __it.next () { none _ => break, some x => ... }` requires `Optional` (`bapel.core`) to be imported.

---

## Grammar & AST

In `cpp_parser/bapel.g4`:
- Add `IN : 'in';` (verifying no identifier conflicts in existing code).
- Extend `forTerm`:
  ```antlr
  forTerm: FOR AMP? IDENTIFIER IN expressionWithoutBlock blockExpr  # forInTerm
         | FOR expressionWithoutBlock? blockExpr                     # forCondTerm
         ;
  ```
- In `bapel/compiler/ast_expr.bpl`: add `for_in_expr` holding `var: String 'm`, `by_ref: bool`, `iter: 'm.MutPtr (AstExpr 'm)`, `body: 'm.MutPtr (AstExpr 'm)`.

---

## Desugaring (`bapel/compiler/ast_desugar.bpl`)

`for_in_expr` desugars completely into existing `IrTerm` nodes — no changes to `IrTerm`, `inferencer`, `typecheck`, `solver`, or `codegen`:

### 1. Value iteration (`for x in coll { body }`)
```bpl
{
  let __it = coll.iter ();
  loop {
    match __it.next () {
      none _ => break,
      some x => { body }
    }
  }
}
```

### 2. Pointer iteration (`for &x in coll { body }`)
```bpl
{
  let __it = coll.iter_ptr ();
  loop {
    match __it.next () {
      none _ => break,
      some x => { body }
    }
  }
}
```

### 3. Discarded element (`for _ in coll { body }`)
Same as #1 with `some _ => { body }`.

### Key Properties
- **`continue` and `break` work automatically**: `__it.next ()` advances on every iteration, so `continue` inside `body` jumps to the next element without infinite-looping.
- **No double-copy for `for x in coll`**: `VecIter::next()` copies the element once into the returned temporary `Optional<T>`. Because `__it.next ()` is a temporary, `print_match_term` binds `auto &x = std::get<1>(__v);` directly into that temporary — **1 copy total**.
- **Zero-copy for `for &x in coll`**: `VecPtrIter::next()` only copies an 8-byte `T*` into `Optional<T*>` — **0 copies of `T`**.
- **Composes with `match` by-ref (`designs/pattern-matching.md`)**:
  ```bpl
  for &d in decls {
    match d.data {
      alias_decl &ad => { ... },
      _ => ()
    }
  }
  ```

---

## Semantics Across Scenarios

| Collection | `for x in c` (`Iterable`) | `for &x in c` (`IterablePtr`) |
|---|---|---|
| `Vec 'r i64` | `x: i64` (local copy) | `x: 'r.MutPtr i64` (mutates `v` via `x.set ...`, region-checked) |
| `Vec 'r MyType` | `x: MyType` (local copy) | `x: 'r.MutPtr MyType` (zero-copy; `x.f` auto-derefs, region-checked) |
| `Vec 'r (Ptr MyType)` | `x: Ptr MyType` (copy of pointer) | `x: 'r.MutPtr (Ptr MyType)` (pointer to slot in `v`) |
| `Slice 'r MyType` | `x: MyType` (local copy) | `x: 'r.Ptr MyType` (read-only zero-copy pointer, region-checked) |
| `Range` / `BitSet` / `Set` | `x: i64` / `bool` / `K` | Compile-time error (no `iter_ptr`) |
| `Map 'r K V` | `kv: (K, V)` (pairs by value) | Compile-time error (keys cannot be mutated); future `for (k, &v) in map.iter_mut_values ()` |
| Generic `fn sum ['c: Iterable 'it, 'it: Iterator i64](c: &'c)` | Works for any `Iterable` | — |
| Generic `fn zero ['r: Region, 'c: IterablePtr 'it, 'it: Iterator ('r.MutPtr i64)](c: &'c)` | — | Works for any mutable `IterablePtr` |

---

## Implementation Plan

1. **Phase 1 — Core Traits, `Vec` Iterators, & `for-in` Desugaring**:
   - Define `Iterator ['item]`, `Iterable ['iter, 'item]`, `IterablePtr ['iter, 'item]` in `bapel/core.bpl`.
   - Implement `VecIter 'r 'a` and `VecPtrIter 'r 'a` (plus `impl Iterator`, `impl Iterable`, `impl IterablePtr`) in `bapel/collections.bpl`.
   - Add `IN` token and `forInTerm` to `cpp_parser/bapel.g4`, regenerate ANTLR4 parser, add `for_in_expr` to `ast_expr.bpl` and `cpp_parser/ast_builder.h`.
   - Desugar `for_in_expr` in `bapel/compiler/ast_desugar.bpl`.
   - Add golden tests (`tests/testdata/in/for_in.bpl` covering `Vec i64`, `Vec Struct`, `for &x`, `for _`, nested loops, `break`, `continue`, generic `Iterator`/`Iterable`, and negative test for `for &x` on value-only iterator).
2. **Phase 2 — Additional Collections & Dogfooding**:
   - Add iterators for `Slice`, `MutSlice`, `Map`, `Set`, and `Range`.
   - Dogfood `for x in` / `for &x in` across `bapel/compiler/` where it simplifies index loops.
3. **Phase 3 — Destructuring Patterns**:
   - Unify `for <pattern> in expr` (e.g., `for (k, &v) in ...`) with `designs/pattern-matching.md` Section 6.3 when destructuring `let` patterns are implemented.
