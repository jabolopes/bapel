module /* tests/testdata/in/bad_is_expr_binding.bpl:2 */bad_is_expr_binding

in "tests/testdata/in/bad_is_expr_binding.bpl" in lines 4-6
imports {
  /* tests/testdata/in/bad_is_expr_binding.bpl:5 */bapel.core
}

in "tests/testdata/in/bad_is_expr_binding.bpl" in lines 8-11 pub fn f(opt: Optional i64) -> bool {
  let b = (opt is some x)
  b
}
