// @expect-error: normalize
module bad_recursive_type_partial_app


type Partial ['a, 'b] = struct {
  x: 'a,
  y: 'b,
  next: Ptr (Partial 'a)
}
