// @expect-error: normalize
module bad_recursive_type_non_regular


type Nested ['a] = variant {
  nil (),
  cons ('a, Ptr (Nested ('a, 'a)))
}
