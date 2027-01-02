module /* tests/testdata/in/variant_struct.bpl:1 */variant_struct

in "tests/testdata/in/variant_struct.bpl" in lines 3-5
imports {
  /* tests/testdata/in/variant_struct.bpl:4 */bapel.region
}

/* tests/testdata/in/variant_struct.bpl:7-13 */ pub type Expr = variant{lit i64, add struct{lhs: i64, rhs: i64}}

in "tests/testdata/in/variant_struct.bpl" in lines 15-17 pub fn wrap_add(a: Expr.add) -> Expr {
  Expr.add a
}

in "tests/testdata/in/variant_struct.bpl" in lines 19-21 pub fn make_expr() -> Expr {
  wrap_add struct Expr.add{lhs = 1, rhs = 2}
}

in "tests/testdata/in/variant_struct.bpl" in lines 23-28 pub fn eval(e: Expr) -> i64 {
  case e {
    lit x -> x
    add p -> + (p.lhs, p.rhs)
}
}

/* tests/testdata/in/variant_struct.bpl:31-37 */ pub type Tree :: Region -> ∗ = fun (r) (variant{leaf i64, branch struct{left: RegionPtr 'r (Tree 'r), right: RegionPtr 'r (Tree 'r)}})

in "tests/testdata/in/variant_struct.bpl" in lines 39-48 pub fn make_branch ['r](reg: RegionHandle 'r, l: Tree 'r, r: Tree 'r) -> Tree 'r {
  let lp = reg.alloc l
  let rp = reg.alloc r
  variant{Tree 'r branch = struct{left = lp.as_ptr (), right = rp.as_ptr ()}}
}
