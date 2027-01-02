module /* tests/testdata/in/polymorphism.bpl:2 */polymorphism

in "tests/testdata/in/polymorphism.bpl" in lines 4-7
imports {
  /* tests/testdata/in/polymorphism.bpl:5 */bapel.core
  /* tests/testdata/in/polymorphism.bpl:6 */bapel.format
}

in "tests/testdata/in/polymorphism.bpl" in lines 9-11 fn id ['a](x: 'a) -> 'a {
  x
}

in "tests/testdata/in/polymorphism.bpl" in lines 13-15 fn callPolymorphic() -> () {
  print [i8] 1
}

in "tests/testdata/in/polymorphism.bpl" in lines 17-20 fn functionSubtyping() -> () {
  let id2: i8 -> i8 = id [i8]
  ()
}
