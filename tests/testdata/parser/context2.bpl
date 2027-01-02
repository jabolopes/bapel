module /* tests/testdata/in/context2.bpl:2 */context2

in "tests/testdata/in/context2.bpl" in lines 5-7
impls {
  /* tests/testdata/in/context2.bpl:6 */ "../impls/context2_impl.bpl"
}

in "tests/testdata/in/context2.bpl" in lines 10-12 fn context2_impl(x: i8) -> i8 {
  x
}
