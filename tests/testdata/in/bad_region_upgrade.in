// @expect-error: typecheck
module bad_region_upgrade

pub type Node = struct {
  val: i64
}

fn f(gp: Global.Ptr Node) -> () {
  let gmp: Global.MutPtr Node = gp;
  ()
}
