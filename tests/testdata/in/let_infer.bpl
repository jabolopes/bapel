module let_infer

imports {
  bapel.collections
  bapel.core
  bapel.format
  bapel.region
}

pub fn test_let_infer() -> i64 {
  let i = 0;
  let x = 1.5;
  let _ = x;
  region r : Global {
    let v = Vec.mk r;
    v.push 42;
    let n = v.size ();
    let sb = StringBuilder.mk r;
    sb.append "hi";
    let s = sb.freeze ();
    let j = 0;
    for j < n {
      j <- j + 1;
    }
    i + j + s.size ()
  }
}
