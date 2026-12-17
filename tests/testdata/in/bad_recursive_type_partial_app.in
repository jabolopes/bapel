// @expect-error: normalize
module bad_recursive_type_partial_app

imports {
  bapel.core
}

type Partial ['a, 'b] = struct {
  x: 'a,
  y: 'b,
  next: Ptr (Partial 'a)
}
