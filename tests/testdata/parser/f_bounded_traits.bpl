module /* tests/testdata/in/f_bounded_traits.bpl:1 */f_bounded_traits

in "tests/testdata/in/f_bounded_traits.bpl" in lines 3-5 pub trait Same ['rhs] {
  in "tests/testdata/in/f_bounded_traits.bpl" in line 4 fn same(self: Self, other: 'rhs) -> bool
}

in "tests/testdata/in/f_bounded_traits.bpl" in lines 7-11 impl Same i64 for i64 {
  in "tests/testdata/in/f_bounded_traits.bpl" in lines 8-10 fn same(self: Self, other: i64) -> bool {
  == (self, other)
}
}

in "tests/testdata/in/f_bounded_traits.bpl" in lines 13-15 fn check_same ['a: Same 'a](x: 'a, y: 'a) -> bool {
  Same.same (x, y)
}

in "tests/testdata/in/f_bounded_traits.bpl" in lines 17-19 fn run(a: i64, b: i64) -> bool {
  && (check_same (a, b), < (a, b))
}
