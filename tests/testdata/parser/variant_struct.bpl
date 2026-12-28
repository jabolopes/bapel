module /* tests/testdata/in/variant_struct.bpl:1 */variant_struct

/* tests/testdata/in/variant_struct.bpl:3-9 */ pub type Expr = variant{lit i64, add struct{lhs: i64, rhs: i64}}

in "tests/testdata/in/variant_struct.bpl" in lines 11-13 pub fn wrap_add(a: Expr.add) -> Expr {
  Expr.add a
}

in "tests/testdata/in/variant_struct.bpl" in lines 15-17 pub fn make_expr() -> Expr {
  wrap_add struct Expr.add{lhs = 1, rhs = 2}
}

in "tests/testdata/in/variant_struct.bpl" in lines 19-24 pub fn eval(e: Expr) -> i64 {
  case e {
    lit x -> x
    add p -> + (p.lhs, p.rhs)
}
}
