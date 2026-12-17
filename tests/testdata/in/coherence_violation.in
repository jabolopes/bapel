// @expect-error: infer
module coherence_violation

imports {
  bapel.core
}

trait MyTrait {
  fn foo(x: &Self) -> ()
}

impl MyTrait for String {
  fn foo(x: &Self) -> () {
    ()
  }
}
