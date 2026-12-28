module variant_struct

imports {
  bapel.core
  bapel.region
}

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

scope ['r: Region] {
  pub type Tree = variant {
    leaf i64,
    branch struct {
      left: 'r.Ptr (Tree 'r),
      right: 'r.Ptr (Tree 'r)
    }
  }

  pub fn make_branch(reg: RegionHandle 'r, l: Tree 'r, r: Tree 'r) -> Tree 'r {
    let lp = reg.alloc l;
    let rp = reg.alloc r;
    variant {
      (Tree 'r) branch = struct {
        left = lp.as_ptr (),
        right = rp.as_ptr ()
      }
    }
  }
}
