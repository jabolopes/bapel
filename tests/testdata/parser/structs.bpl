module /* tests/testdata/in/structs.bpl:1 */structs

/* tests/testdata/in/structs.bpl:3 */ type Single = struct{x: i8}

/* tests/testdata/in/structs.bpl:4 */ type Point = struct{x: i8, y: i16}

in "tests/testdata/in/structs.bpl" in lines 6-8 fn mkStruct1() -> Point {
  struct Point{x = 1, y = 2}
}

in "tests/testdata/in/structs.bpl" in lines 10-12 fn mkStruct2() -> Point {
  struct Point{x = 1 [i8], y = 2 [i16]}
}

in "tests/testdata/in/structs.bpl" in lines 14-29 fn mkStruct3() -> Point {
  let r1: Point = struct{x = 0, y = 0}
  let r2: Point = struct{x = 0 [i8], y = 0 [i16]}
  let x: i8 = r1.x
  let y: i16 = r1.y
  r1.x <- 3
  r1.y <- 4
  r1.0 <- 3
  r1.1 <- 4
  let r: Point = r1
  r
}

in "tests/testdata/in/structs.bpl" in lines 31-33 fn getStruct1(r: Single) -> i8 {
  r.x
}

in "tests/testdata/in/structs.bpl" in lines 35-37 fn getStruct2(r: Point) -> i16 {
  r.y
}

in "tests/testdata/in/structs.bpl" in lines 39-41 fn mkPoint1() -> Point {
  struct{x = 1, y = 2}
}

in "tests/testdata/in/structs.bpl" in lines 43-45 fn mkPoint2() -> Point {
  struct{x = 1 [i8], y = 2 [i16]}
}

in "tests/testdata/in/structs.bpl" in lines 47-62 fn mkPoint3() -> Point {
  let r1: Point = struct{x = 0, y = 0}
  let r2: Point = struct{x = 0 [i8], y = 0 [i16]}
  let x: i8 = r1.x
  let y: i16 = r1.y
  r1.x <- 3
  r1.y <- 4
  r1.0 <- 3
  r1.1 <- 4
  let r: Point = r1
  r
}

in "tests/testdata/in/structs.bpl" in lines 64-66 fn getPoint1(p: Point) -> i8 {
  p.x
}

in "tests/testdata/in/structs.bpl" in lines 68-70 fn getPoint2(p: Point) -> i16 {
  p.y
}
