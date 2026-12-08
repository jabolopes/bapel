// @expect-error: typecheck
module bad_region_mutptr_covariant

pub type Node = struct {
  val: i64
}

fn f(gmp: Global.MutPtr Node) -> () {
  region rpc : Global {
    let rmp: rpc.MutPtr Node = gmp;
    ()
  };
}
