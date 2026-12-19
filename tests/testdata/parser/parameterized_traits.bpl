module /* tests/testdata/in/parameterized_traits.bpl:1 */parameterized_traits

in "tests/testdata/in/parameterized_traits.bpl" in lines 3-6
impls {
  /* tests/testdata/in/parameterized_traits.bpl:4 */ "ptr.h"
  /* tests/testdata/in/parameterized_traits.bpl:5 */ "vector.h"
}

/* tests/testdata/in/parameterized_traits.bpl:8 */ pub Ptr::mk: forall ['a] 'a -> Ptr 'a

/* tests/testdata/in/parameterized_traits.bpl:9 */ pub Ptr::get: forall ['a] Ptr 'a -> 'a

/* tests/testdata/in/parameterized_traits.bpl:10 */ pub vector_get: forall ['a] (Ptr (Vector 'a), i64) -> 'a

/* tests/testdata/in/parameterized_traits.bpl:14 */ type Ptr :: ∗ -> ∗

/* tests/testdata/in/parameterized_traits.bpl:16 */ type Vector :: ∗ -> ∗

in "tests/testdata/in/parameterized_traits.bpl" in lines 19-21 pub trait Indexable ['elem] {
  in "tests/testdata/in/parameterized_traits.bpl" in line 20 fn get(v: Ptr Self, index: i64) -> 'elem
}

in "tests/testdata/in/parameterized_traits.bpl" in lines 23-27 impl ['a] Indexable 'a for Vector 'a {
  in "tests/testdata/in/parameterized_traits.bpl" in lines 24-26 fn get(v: Ptr Self, index: i64) -> 'a {
  vector_get (v, index)
}
}

in "tests/testdata/in/parameterized_traits.bpl" in lines 29-31 fn run(v: Ptr (Vector i8)) -> i8 {
  Indexable::get (v, 0)
}
