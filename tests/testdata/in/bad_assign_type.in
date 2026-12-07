// @expect-error: typecheck
module bad_assign_type

pub type Point = struct {
  x: i64,
  y: i64
}

fn f() -> () {
  let p: Point = struct { x = 1, y = 2 };
  p.x <- true;
}
