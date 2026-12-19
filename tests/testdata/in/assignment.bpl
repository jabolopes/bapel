module assignment

imports {
  bapel.core
}

pub type Point = struct {
  x: i64,
  y: i64
}

pub type Outer = struct {
  inner: Point
}

pub type OuterPtr = struct {
  inner_ptr: &Point
}

fn assignPrimitive() -> i64 {
  let x: i64 = 1;
  x <- 2;
  x
}

fn assignStructField() -> Point {
  let p: Point = struct { x = 1, y = 2 };
  p.x <- 10;
  p.y <- 20;
  p
}

fn assignNestedField() -> Outer {
  let o: Outer = struct { inner = struct { x = 1, y = 2 } };
  o.inner.x <- 30;
  o
}

fn assignThroughPtr(p: &Point) -> () {
  p.x <- 40;
  (*p).y <- 50;
}

fn assignChainedPtr(o: &OuterPtr) -> () {
  o.inner_ptr.x <- 55;
}

fn assignDerefPtr(q: &i64) -> () {
  *q <- 60;
}

fn assignTupleElem() -> (i64, bool) {
  let t: (i64, bool) = (1, false);
  t.0 <- 70;
  t.1 <- true;
  t
}

fn assignTupleDestructure() -> i64 {
  let a: i64 = 0;
  let b: bool = false;
  (a, b) <- (80, true);
  if b { a } else { 0 }
}

fn assignVariant() -> Result i64 i32 {
  let r: Result i64 i32 = Result::err 1;
  r <- Result::ok 90;
  r
}

fn getVal() -> Result i64 i32 {
  Result::ok 100
}

fn assignHoistedRhs(p: &Point, cond: bool) -> Result () i32 {
  p.x <- getVal ()?;
  p.y <- if cond { 1 } else { 2 };
  Result::ok ()
}
