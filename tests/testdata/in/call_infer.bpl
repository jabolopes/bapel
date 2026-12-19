module call_infer

imports {
  bapel.collections
  bapel.core
  bapel.region
}

type Holder ['r: Region] = struct {
  items: Vec 'r i64,
  opt: Optional i64
}

pub fn test_opt(flag: bool) -> Optional i64 {
  if flag {
    Optional::some 42
  } else {
    Optional::none ()
  }
}

pub fn test_res(flag: bool) -> Result i64 i64 {
  if flag {
    return Result::ok 1;
  }
  Result::err 2
}

pub fn test_tuple(flag: bool) -> (Optional i64, i64) {
  if flag {
    return (Optional::none (), 0);
  }
  (Optional::some 7, 1)
}

pub fn test_collections() -> i64 {
  region r : Global {
    let v = Vec::mk r;
    v.push 10;
    let m = Map::mk r;
    let k = String::from_view (r, "a");
    m.insert (k, 20);
    let s = Set::mk r;
    s.insert k;
    let h: Holder r = struct {
      items = Vec::empty (),
      opt = Optional::none ()
    };
    let _ = h;
    v.size () + m.size () + s.size ()
  }
}
