module region_collections

imports {
  bapel.collections
  bapel.core
  bapel.format
  bapel.region
}

fn testRegionCollections() -> i64 {
  region r : Global {
    let v: Vec r i64 = Vec.mk [r, i64] r;
    v.push 10;
    v.push 20;
    let ms: MutSlice r i64 = v.as_mut_slice ();
    ms.set (0, 12);
    let sl: Slice r i64 = v.as_slice ();
    let sum: i64 = sl.get 0 + sl.get 1;

    let sb: StringBuilder r = StringBuilder.mk [r] r;
    sb.append "hello ";
    sb.append "world";
    let rs: String r = sb.freeze ();
    let rs2: String r = rs.clone_into r;
    let slen: i64 = rs2.size ();

    let m: Map r (String r) i64 = Map.mk [r, String r, i64] r;
    m.insert ("a", 7);
    let k: String r = "a";
    let opt: Optional i64 = m.get (&k);
    let mv: i64 = match opt { some v => v, none _ => 0 };
    sum + slen + mv
  }
}
