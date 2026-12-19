module region_global

imports {
  bapel.core
  bapel.region
}

pub type Node = struct {
  val: i64
}

fn testGlobalAlloc() -> i64 {
  let p: GlobalMutPtr Node = global_alloc (struct { val = 42 });
  if !(p.is_set ()) {
    return 0;
  }
  p.set (struct { val = 99 });
  let rp: GlobalPtr Node = p.as_ptr ();
  if rp.is_set () {
    let n: Node = rp.get ();
    return n.val;
  }
  0
}

fn testUnsetAndOom() -> bool {
  let u: GlobalPtr i64 = GlobalPtr::unset ();
  !(u.is_set ()) && !(global_is_oom ())
}
