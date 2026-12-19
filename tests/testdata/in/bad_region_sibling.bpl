// @expect-error: typecheck
module bad_region_sibling

pub type Node = struct {
  val: i64
}

fn f(gp: Global.Ptr Node) -> () {
  region r1 : Global {
    let p1: r1.Ptr Node = gp;
    region r2 : Global {
      let p2: r2.Ptr Node = p1;
      ()
    };
  };
}
