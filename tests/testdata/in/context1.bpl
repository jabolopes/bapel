// @skip-stage: cpp_compile
module context1


// Allowed to shadow imported symbols.
fn print() -> () {
  ()
}

fn callPrint() -> () {
  print ()
}
