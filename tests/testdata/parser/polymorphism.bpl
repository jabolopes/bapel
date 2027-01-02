module /* tests/testdata/in/polymorphism.bpl:2 */polymorphism

in "tests/testdata/in/polymorphism.bpl" in lines 4-6
imports {
  /* tests/testdata/in/polymorphism.bpl:5 */bapel.format
}

in "tests/testdata/in/polymorphism.bpl" in lines 8-10 fn id ['a](x: 'a) -> 'a {
  x
}

in "tests/testdata/in/polymorphism.bpl" in lines 12-14 fn callPolymorphic() -> () {
  print [i8] 1
}

in "tests/testdata/in/polymorphism.bpl" in lines 16-19 fn functionSubtyping() -> () {
  let id2: i8 -> i8 = id [i8]
  ()
}
