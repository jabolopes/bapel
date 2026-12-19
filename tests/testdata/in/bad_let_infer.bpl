// @expect-error: infer
module bad_let_infer

imports {
  bapel.collections
  bapel.core
  bapel.region
}

pub fn test_unconstrained() -> () {
  region r : Global {
    let v = Vec::mk r;
    ()
  }
}
