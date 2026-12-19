module /* tests/testdata/in/context1.bpl:2 */context1

in "tests/testdata/in/context1.bpl" in lines 4-6
imports {
  /* tests/testdata/in/context1.bpl:5 */bapel.core
}

in "tests/testdata/in/context1.bpl" in lines 9-11 fn print() -> () {
  ()
}

in "tests/testdata/in/context1.bpl" in lines 13-15 fn callPrint() -> () {
  print ()
}
