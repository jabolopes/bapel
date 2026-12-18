module /* tests/testdata/in/bad_traits_anonymous_struct.in:2 */bad_traits_anonymous_struct

in "tests/testdata/in/bad_traits_anonymous_struct.in" in lines 4-6
impls {
  /* tests/testdata/in/bad_traits_anonymous_struct.in:5 */ "ptr.h"
}

/* tests/testdata/in/bad_traits_anonymous_struct.in:8 */ pub Ptr::mk: forall ['a] 'a -> Ptr 'a

/* tests/testdata/in/bad_traits_anonymous_struct.in:9 */ pub Ptr::get: forall ['a] Ptr 'a -> 'a

/* tests/testdata/in/bad_traits_anonymous_struct.in:13 */ type Ptr :: ∗ -> ∗

in "tests/testdata/in/bad_traits_anonymous_struct.in" in lines 15-17 trait Size {
  in "tests/testdata/in/bad_traits_anonymous_struct.in" in line 16 fn size(s: Ptr Self) -> i64
}

/* tests/testdata/in/bad_traits_anonymous_struct.in:19-22 */ type Point = struct{x: i64, y: i64}

in "tests/testdata/in/bad_traits_anonymous_struct.in" in lines 24-28 impl Size for Point {
  in "tests/testdata/in/bad_traits_anonymous_struct.in" in lines 25-27 fn size(p: Ptr Self) -> i64 {
  + (Ptr::get p.x, Ptr::get p.y)
}
}

in "tests/testdata/in/bad_traits_anonymous_struct.in" in lines 30-33 fn run() -> i64 {
  let p = struct{x = 10, y = 20}
  Ptr::mk p.size ()
}
