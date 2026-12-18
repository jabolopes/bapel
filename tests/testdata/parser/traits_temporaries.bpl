module /* tests/testdata/in/traits_temporaries.in:1 */traits_temporaries

in "tests/testdata/in/traits_temporaries.in" in lines 3-5
impls {
  /* tests/testdata/in/traits_temporaries.in:4 */ "ptr.h"
}

/* tests/testdata/in/traits_temporaries.in:7 */ pub Ptr::mk: forall ['a] 'a -> Ptr 'a

/* tests/testdata/in/traits_temporaries.in:8 */ pub Ptr::get: forall ['a] Ptr 'a -> 'a

/* tests/testdata/in/traits_temporaries.in:12 */ type Ptr :: ∗ -> ∗

in "tests/testdata/in/traits_temporaries.in" in lines 14-16 trait Size {
  in "tests/testdata/in/traits_temporaries.in" in line 15 fn size(s: Ptr Self) -> i64
}

/* tests/testdata/in/traits_temporaries.in:18 */ type S = struct{x: i64}

in "tests/testdata/in/traits_temporaries.in" in lines 20-24 impl Size for S {
  in "tests/testdata/in/traits_temporaries.in" in lines 21-23 fn size(s: Ptr Self) -> i64 {
  Ptr::get s.x
}
}

in "tests/testdata/in/traits_temporaries.in" in lines 26-28 fn make_s(val: i64) -> S {
  struct{x = val}
}

in "tests/testdata/in/traits_temporaries.in" in lines 30-32 fn printSize ['t: Size](x: Ptr 't) -> i64 {
  Size::size x
}

in "tests/testdata/in/traits_temporaries.in" in lines 34-38 fn run() -> i64 {
  let a: i64 = printSize [S] (Ptr::mk (make_s 10))
  let b: i64 = Size::size (Ptr::mk (make_s 20))
  + (a, b)
}
