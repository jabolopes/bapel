// @expect-error: infer
module context2


impls {
  "../impls/context2_impl.bpl"
}

// Not allowed to redefine symbols from implementation files.
fn context2_impl(x: i8) -> i8 {
  x
}
