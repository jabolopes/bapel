module /* tests/testdata/in/context3.bpl:1 */context3

in "tests/testdata/in/context3.bpl" in lines 3-5 fn x() -> () {
  ()
}

in "tests/testdata/in/context3.bpl" in lines 8-10 fn y(x: i8) -> i8 {
  x
}

in "tests/testdata/in/context3.bpl" in lines 13-16 fn z() -> i16 {
  let x: i16 = 0
  x
}
