module /* tests/testdata/in/context1.bpl:2 */context1

in "tests/testdata/in/context1.bpl" in lines 6-8 fn print() -> () {
  ()
}

in "tests/testdata/in/context1.bpl" in lines 10-12 fn callPrint() -> () {
  print ()
}
