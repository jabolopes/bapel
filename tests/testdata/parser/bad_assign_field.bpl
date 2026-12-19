module /* tests/testdata/in/bad_assign_field.bpl:2 */bad_assign_field

/* tests/testdata/in/bad_assign_field.bpl:4-7 */ pub type Point = struct{x: i64, y: i64}

in "tests/testdata/in/bad_assign_field.bpl" in lines 9-12 fn f() -> () {
  let p: Point = struct{x = 1, y = 2}
  p.nonexistent <- 1
  ()
}
