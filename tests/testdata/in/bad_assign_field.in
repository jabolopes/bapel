// @expect-error: infer
module bad_assign_field

pub type Point = struct {
  x: i64,
  y: i64
}

fn f() -> () {
  let p: Point = struct { x = 1, y = 2 };
  p.nonexistent <- 1;
}
