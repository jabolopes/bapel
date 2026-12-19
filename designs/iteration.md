# Iteration in Bapel

This document specifies how `for-in` iteration works in Bapel: its syntax, core traits, desugaring, standard library iterators, region soundness, and how to write generic code or custom iterators.

---

## 1. Syntax

Bapel provides three `for-in` forms:

```bpl
// 1. Value iteration (binds each element by value)
for x in expr {
  ...
}

// 2. Pointer iteration (binds a region pointer to each element)
for &x in expr {
  ...
}

// 3. Discarded element
for _ in expr {
  ...
}
```

Grammar (`cpp_parser/bapel.g4`):

```antlr
forTerm: FOR AMP? IDENTIFIER IN expressionWithoutBlock blockExpr  # forInTerm
       | FOR expressionWithoutBlock? blockExpr                     # forCondTerm
       ;
```

- `break` exits the enclosing `for-in` loop.
- `continue` advances immediately to the next element.
- `return` exits the enclosing function.
- `for-in` expressions evaluate to `()`.

---

## 2. Core Traits (`bapel.core`)

Iteration is defined by three traits in `bapel/core.bpl`:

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

- **`Iterator ['item]`** produces a sequence of elements of type `'item`, returning `Optional::some item` while elements remain and `Optional::none ()` when exhausted.
- **`Iterable ['iter]`** is implemented by collections that can be iterated by value (`for x in coll`).
- **`IterablePtr ['iter]`** is implemented only by memory-backed collections that can yield region pointers to their elements (`for &x in coll`):
  - Mutable collections (`Vec 'r 'a`, `MutSlice 'r 'a`) yield `'r.MutPtr 'a`.
  - Read-only collections (`Slice 'r 'a`) yield `'r.Ptr 'a`.
  - Value-only or immutable-key collections (`Range`, `Map`, `Set`) intentionally do **not** implement `IterablePtr`, so `for &x in coll` is rejected at compile time.

---

## 3. Desugaring

`for-in` has no dedicated Core IR node. In `bapel/compiler/ast_desugar.bpl`, it desugars directly into `block`, `let`, `loop`, `match`, and `break`:

### Value iteration (`for x in expr { body }`)
```bpl
{
  let __it = expr.iter ();
  loop {
    match __it.next () {
      none _ => break,
      some x => { body }
    }
  }
}
```

### Pointer iteration (`for &x in expr { body }`)
```bpl
{
  let __it = expr.iter_ptr ();
  loop {
    match __it.next () {
      none _ => break,
      some x => { body }
    }
  }
}
```

### Discarded element (`for _ in expr { body }`)
Same as value iteration with `some _ => { body }`.

### Performance & Semantics
- **Zero heap/region allocation:** All standard iterators are small stack values.
- **Single copy for `for x in coll`:** `__it.next ()` returns a temporary `Optional 'item`, and `match` binds `x` directly into that temporary.
- **Zero-copy for `for &x in coll`:** `__it.next ()` returns an `Optional` holding an 8-byte pointer (`'r.MutPtr 'a` or `'r.Ptr 'a`). Field access (`x.field`) and method calls auto-deref through the pointer; reading/writing the pointed-to value uses `x.get ()` / `x.set val`.
- **Safe `continue`:** Because `__it.next ()` advances on every iteration of `loop`, `continue` inside `body` always advances to the next element.
- **`bapel.core` requirement:** Because desugaring expands to `match` over `Optional`, modules using `for-in` must import `bapel.core`.

---

## 4. Standard Library Iterators (`bapel.collections`)

| Collection | `for x in c` (`Iterable`) | `for &x in c` (`IterablePtr`) | Iterator Type(s) |
|---|---|---|---|
| `Vec 'r 'a` | `x: 'a` | `x: 'r.MutPtr 'a` | `VecIter 'r 'a`, `VecPtrIter 'r 'a` |
| `Slice 'r 'a` | `x: 'a` | `x: 'r.Ptr 'a` (read-only) | `SliceIter 'r 'a`, `SlicePtrIter 'r 'a` |
| `MutSlice 'r 'a` | `x: 'a` | `x: 'r.MutPtr 'a` | `MutSliceIter 'r 'a`, `MutSlicePtrIter 'r 'a` |
| `Map 'r 'k 'v` | `kv: ('k, 'v)` | Compile-time error | `MapIter 'r 'k 'v` |
| `Set 'r 'k` | `k: 'k` | Compile-time error | `SetIter 'r 'k` |
| `Range` | `i: i64` | Compile-time error | `Range` (self-iterable) |

### Examples

```bpl
// Vec: value iteration
for x in v {
  sum <- sum + x;
}

// Vec: in-place mutation via region pointer
for &x in v {
  x.set (x.get () * 10);
}

// Vec of structs: zero-copy field access (auto-deref)
for &p in points {
  px <- px + p.x;
}

// Half-open integer range [0, n)
for i in Range::mk (0, n) {
  ...
}

// Map entries (key, value)
for kv in mp {
  total <- total + kv.0 + kv.1;
}

// Set elements
for k in st {
  total <- total + k;
}
```

---

## 5. Regions & Lifetimes

- **Region-parameterized iterators:** `VecIter 'r 'a`, `VecPtrIter 'r 'a`, `SliceIter 'r 'a`, `SlicePtrIter 'r 'a`, `MutSliceIter 'r 'a`, `MutSlicePtrIter 'r 'a`, `MapIter 'r 'k 'v`, and `SetIter 'r 'k` carry the collection's region `'r`, so an iterator cannot escape `'r`.
- **Region-sound element pointers:** `for &x in coll` yields `'r.MutPtr 'a` (or `'r.Ptr 'a`), so the region escape checker prevents returning or storing `x` outside `'r`.
- **Known limitation (iterator invalidation):** Mutating a collection's structure while iterating it (e.g., `v.push ...` inside `for &x in v`) can reallocate the backing buffer and invalidate `x` until borrow/exclusivity checking is implemented.

---

## 6. Writing Generic Code & Custom Iterators

### Generic functions over collections

```bpl
fn sum ['c: Iterable 'it, 'it: Iterator i64](c: &'c) -> i64 {
  let total = 0;
  for x in c {
    total <- total + x;
  }
  total
}

fn zero ['r: Region, 'c: IterablePtr 'it, 'it: Iterator ('r.MutPtr i64)](c: &'c) -> () {
  for &x in c {
    x.set 0;
  }
}
```

### Custom iterators

Any type implementing `Iterator 'item` and `Iterable Self` (or a separate iterator struct) works with `for x in`:

```bpl
pub type StepRange = struct { cur: i64, end: i64, step: i64 }

impl Iterator i64 for StepRange {
  fn next(self: &Self) -> Optional i64 {
    let i = self.cur;
    if i < self.end {
      self.cur <- i + self.step;
      Optional::some i
    } else {
      Optional::none ()
    }
  }
}

impl Iterable StepRange for StepRange {
  fn iter(self: &Self) -> StepRange {
    *self
  }
}
```

---

## 7. Future Extensions

- **Destructuring patterns** (`for (k, v) in mp`, `for (k, &v) in ...`): tracked under Extended Pattern Matching (`designs/features.md` #2).
- **Associated types:** Once traits support associated types (`type Iter`), `Iterable` and `IterablePtr` will no longer need the `'iter` type parameter.
