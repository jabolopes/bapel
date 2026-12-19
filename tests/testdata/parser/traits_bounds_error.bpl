module /* tests/testdata/in/traits_bounds_error.bpl:2 */traits_bounds_error

in "tests/testdata/in/traits_bounds_error.bpl" in lines 4-6
impls {
  /* tests/testdata/in/traits_bounds_error.bpl:5 */ "ptr.h"
}

/* tests/testdata/in/traits_bounds_error.bpl:8 */ pub Ptr::mk: forall ['a] 'a -> Ptr 'a

/* tests/testdata/in/traits_bounds_error.bpl:9 */ pub Ptr::get: forall ['a] Ptr 'a -> 'a

/* tests/testdata/in/traits_bounds_error.bpl:13 */ type Ptr :: ∗ -> ∗

in "tests/testdata/in/traits_bounds_error.bpl" in lines 15-17 trait Size {
  in "tests/testdata/in/traits_bounds_error.bpl" in line 16 fn size(s: Ptr Self) -> i64
}

/* tests/testdata/in/traits_bounds_error.bpl:19 */ type S = struct{x: i64}

in "tests/testdata/in/traits_bounds_error.bpl" in lines 21-25 impl Size for S {
  in "tests/testdata/in/traits_bounds_error.bpl" in lines 22-24 fn size(s: Ptr Self) -> i64 {
  Ptr::get s.x
}
}

/* tests/testdata/in/traits_bounds_error.bpl:27 */ type Unrelated = struct{y: i64}

in "tests/testdata/in/traits_bounds_error.bpl" in lines 29-31 fn printSize ['t: Size](x: Ptr 't) -> i64 {
  Size::size x
}

in "tests/testdata/in/traits_bounds_error.bpl" in lines 33-36 fn run() -> i64 {
  let u: Unrelated = struct{y = 42}
  printSize [Unrelated] (Ptr::mk u)
}
