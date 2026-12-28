module variant_struct

pub type Expr = variant {
  lit i64,
  add struct {
    lhs: i64,
    rhs: i64
  }
}

pub fn wrap_add(a: Expr.add) -> Expr {
  Expr.add a
}

pub fn make_expr() -> Expr {
  wrap_add (struct Expr.add { lhs = 1, rhs = 2 })
}

pub fn eval(e: Expr) -> i64 {
  match e {
    lit x => x,
    add p => p.lhs + p.rhs
  }
}
