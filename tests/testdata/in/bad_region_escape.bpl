// @expect-error: typecheck
module bad_region_escape

pub type Node = struct {
  val: i64
}

fn leak(gp: Global.Ptr Node) -> Global.Ptr Node {
  region rpc : Global {
    let rp: rpc.Ptr Node = gp;
    rp
  }
}
