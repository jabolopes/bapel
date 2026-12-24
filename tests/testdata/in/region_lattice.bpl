module region_lattice

imports {
  bapel.collections
  bapel.core
  bapel.region
}

pub type Node = struct {
  val: i64
}

fn acceptGlobal(p: Global.Ptr Node) -> () {
  ()
}

fn acceptAny ['r: Region](p: 'r.Ptr Node) -> () {
  ()
}

fn testCovariantPtr(sp: Static.Ptr Node, gp: Global.Ptr Node, gmp: Global.MutPtr Node) -> () {
  // Static <: Global
  acceptGlobal sp;
  // Global.MutPtr <: Global.Ptr (downgrade)
  acceptGlobal gmp;
  // Static.Ptr <: rpc.Ptr and Global.Ptr <: rpc.Ptr
  region rpc : Global {
    let p1: rpc.Ptr Node = sp;
    let p2: rpc.Ptr Node = gp;
    let p3: rpc.Ptr Node = gmp;
    acceptAny [rpc] p1;
    acceptAny [rpc] p2;
    acceptAny [rpc] p3;
    region child : rpc {
      let p4: child.Ptr Node = p1;
      acceptAny [child] p4;
    };
  };
}

fn testNonEscapingReturn(gp: Global.Ptr Node) -> Global.Ptr Node {
  region rpc : Global {
    gp
  }
}

fn testRegionPtrOps ['r: Region](rp: 'r.Ptr Node, rmp: 'r.MutPtr Node) -> i64 {
  if !(rp.is_set ()) {
    return 0;
  }
  if rmp.is_set () {
    rmp.val <- 99;
  }
  rp.val
}

fn testRegionJoin(cond: bool, sp: Static.Ptr Node, gp: Global.Ptr Node, gmp: Global.MutPtr Node) -> () {
  region rpc : Global {
    let p_rpc: rpc.MutPtr Node = rpc.alloc (struct { val = 7 });
    let j1: rpc.Ptr Node = if cond { gp } else { p_rpc };
    let j1_inferred = if cond { gp } else { p_rpc };
    let j2: rpc.Ptr Node = if cond { gmp } else { p_rpc };
    let j3: Global.Ptr Node = if cond { sp } else { gmp };
    acceptAny [rpc] j1;
    acceptAny [rpc] j1_inferred;
    acceptAny [rpc] j2;
    acceptGlobal j3;
    ()
  }
}

fn acceptSlice ['r: Region](s: Slice 'r i64) -> i64 {
  s.size ()
}

fn acceptStr ['r: Region](s: String 'r) -> i64 {
  s.size ()
}

fn testCovariantSliceAndString(cond: bool, gs: Slice Global i64, gstr: String Global) -> i64 {
  region rpc : Global {
    let v: Vec rpc i64 = Vec.mk [rpc, i64] rpc;
    v.push 42;
    let ms: MutSlice rpc i64 = v.as_mut_slice ();
    // MutSlice rpc <: Slice rpc (downgrade)
    let s1: Slice rpc i64 = ms;
    // Slice Global <: Slice rpc (covariant)
    let s2: Slice rpc i64 = gs;
    // RegionString Global <: RegionString rpc (covariant)
    let rs1: String rpc = gstr;
    let rs2: String rpc = "hi".clone_into rpc;
    // Lattice join for Slice and RegionString
    let js: Slice rpc i64 = if cond { gs } else { ms };
    let jstr: String rpc = if cond { gstr } else { rs2 };
    acceptSlice [rpc] s1 + acceptSlice [rpc] s2 + acceptSlice [rpc] js + acceptStr [rpc] rs1 + acceptStr [rpc] jstr
  }
}
