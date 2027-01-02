// @skip-stage: cpp_compile
module polymorphism

imports {
  bapel.core
  bapel.format
}

fn id['a](x: 'a) -> 'a {
  x
}

fn callPolymorphic() -> () {
  print [i8] 1
}

fn functionSubtyping() -> () {
  let id2: i8 -> i8 = id [i8];
  ()
}
