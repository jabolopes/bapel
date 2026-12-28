module /* tests/testdata/in/variant_struct.bpl:1 */variant_struct

in "tests/testdata/in/variant_struct.bpl" in lines 3-6
imports {
  /* tests/testdata/in/variant_struct.bpl:4 */bapel.core
  /* tests/testdata/in/variant_struct.bpl:5 */bapel.region
}

/* tests/testdata/in/variant_struct.bpl:8-14 */ pub type Expr = variant{lit i64, add struct{lhs: i64, rhs: i64}}

in "tests/testdata/in/variant_struct.bpl" in lines 16-18 pub fn wrap_add(a: Expr.add) -> Expr {
  Expr.add a
}

in "tests/testdata/in/variant_struct.bpl" in lines 20-22 pub fn make_expr() -> Expr {
  wrap_add struct Expr.add{lhs = 1, rhs = 2}
}

in "tests/testdata/in/variant_struct.bpl" in lines 24-29 pub fn eval(e: Expr) -> i64 {
  case e {
    lit x -> x
    add p -> + (p.lhs, p.rhs)
}
}

/* tests/testdata/in/variant_struct.bpl:32-38 */ pub type Tree :: Region -> ∗ = fun (r) (variant{leaf i64, branch struct{left: RegionPtr 'r (Tree 'r), right: RegionPtr 'r (Tree 'r)}})

in "tests/testdata/in/variant_struct.bpl" in lines 40-49 pub fn make_branch ['r](reg: RegionHandle 'r, l: Tree 'r, r: Tree 'r) -> Tree 'r {
  let lp = reg.alloc l
  let rp = reg.alloc r
  variant{Tree 'r branch = struct{left = lp.as_ptr (), right = rp.as_ptr ()}}
}
