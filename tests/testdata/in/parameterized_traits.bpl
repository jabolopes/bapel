module parameterized_traits

impls {
  "ptr.h"
  "vector.h"
}
extern {
  pub Ptr::mk: forall ['a] 'a -> Ptr 'a
  pub Ptr::get: forall ['a] Ptr 'a -> 'a
  pub vector_get: forall ['a] (&Vector 'a, i64) -> 'a
}


type Ptr ['a]

type Vector ['a]


pub trait Indexable ['elem] {
  fn get(v: &Self, index: i64) -> 'elem
}

impl ['a] Indexable 'a for (Vector 'a) {
  fn get(v: &Self, index: i64) -> 'a {
    vector_get (v, index)
  }
}

fn run(v: &Vector i8) -> i8 {
  Indexable::get (v, 0)
}
