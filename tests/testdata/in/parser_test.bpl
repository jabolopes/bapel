// @skip-stage: normalize, infer, typecheck, cpp_codegen, cpp_compile
module parser

imports {
  core
  vec
}

impls {
  "f1.bpl"
  "f2.cc"
}

pub f: i8

fn assign() -> () {
  r <- 1;
  r <- x;
  (r1, r2) <- (a1, a2);
  r <- f0 ();
  r <- f1 x;
  r <- f2 (x, y);
  r <- x.1;
  r <- x.y;
  r <- - a;
  r <- a + b
}

fn expression() -> () {
  x;
  f0 ();
  f1 x;
  f2 (x, y);
  a.1;
  a.x;
  - a;
  a + b;
  ! a;
  1 [i8]
}

fn operators() -> () {
  a != b;
  a == b;
  a > b;
  a >= b;
  a < b;
  a <= b;
  a + b;
  a - b;
  a * b;
  a / b;
  !a
}

fn projection() -> () {
  x.a;
  x.a ()
}

fn term() -> () {
  x <- 1;

  if x {
    0
  } else {
    1
  }

  if !x {
    0
  } else {
    1
  }

  if x [i8] {
    0
  } else {
    1
  }

  ();

  (x, x);

  x
}

fn fn1() -> () {
  ()
}

fn fn2(a: i32) -> () {
  ()
}

fn fn3() -> i64 {
  ()
}

fn fn4(a: [i32], b: i64) -> () {
  ()
}

fn fn5(a: [i32], b: i64) -> (i32, [i64]) {
  ()
}

fn fn6['a](x: 'a) -> 'a {
  ()
}

fn fn7['a, 'b](x: 'a, y: 'b) -> ('a, 'b) {
  ()
}

fn matchTerms() -> () {
  match v {none l => l}
  match v {none l => l, some r => v1}
  match v {
    none l => l,
  }
  match v {
    none l => l,
    some r => v1,
  }
  match v {
    none l => { l },
    some r => v1,
  }
  match v {
    none l => {
      l
    },
    some r => v1,
  }
  match v {
    none l => {
      l
    },
    some r => {
      v1
    },
  }

  let v2: V = match v {none l => l};
  let v2: V = match v {none l => l, some r => v1};
  let v2: V = match v {
    none l => l,
  };
  let v2: V = match v {
    none l => l,
    some r => v1,
  };
  let v2: V = match v {
    none l => { l },
    some r => v1,
  };
  let v2: V = match v {
    none l => {
      l
    },
    some r => v1,
  };
  let v2: V = match v {
    none l => {
      l
    },
    some r => {
      v1
    },
  };

  let v2: V = match variant{V left = l} {
    left l => {
      l
    },
    right r => 0,
  };

  ()
}

fn structTerms() -> () {
  struct{};
  struct{a = 0};
  struct{a = 0, b = 1};
  struct{
    a = 0,
  };
  struct{
    a = 0,
    b = 1,
  };

  let s: S = struct{};
  let s: S = struct{a = 0};
  let s: S = struct{a = 0, b = 1};
  let s: S = struct{
    a = 0,
  };
  let s: S = struct{
    a = 0,
    b = 1,
  };

  s <- struct{};
  s <- struct{a = 0};
  s <- struct{a = 0, b = 1};
  s <- struct{
    a = 0,
  };
  s <- struct{
    a = 0,
    b = 1,
  };

  ()
}

fn variantTerms() -> () {
  variant{V left = l};
  variant{
    V left = l
  };

  let v: V = variant{V left = l};
  let v: V = variant{
    V left = l
  };

  v <- variant{V left = l};
  v <- variant{
    P left = l
  };

  ()
}

// Comment.
fn comments() -> () {
  // Comment.
  ()
}

fn conditionals() -> () {
  if a { b }
  if a { b } else { c }
  if a { b } else if c { d }
  if a { b } else if c { d } else { e }
  ()
}

fn blocks() -> () {
  { () }
  {
    { () }
    { () }
  }
  ()
}

fn loops() -> () {
  for x < 10 {
    ()
  };
  ()
}

decl x: i8
decl x: i16
decl x: struct{}
decl x: struct{a: i8}
decl x: struct{a: i8, b: i16}
decl x: struct{
  a: i8,
}
decl x: struct{
  a: i8,
  b: i16,
}
decl x: variant{left i8}
decl x: variant{left i8, right i16}
decl x: variant{
  left i8,
}
decl x: variant{
  left i8,
  right i16,
}
decl x: ()
decl x: (i8, i16)
decl x: [i8, 10]
decl x: () -> ()
decl x: i8 -> i16
decl x: i8 -> (i8, i16)
decl x: (i8, i16) -> i8
decl x: (i8, i16) -> (i8, i16)
decl x: forall ['a] 'a -> 'a

type T = struct{}
type T = struct{a: i8}
type T = struct{a: i8, b: i16}
type T = struct{
  a: i8,
}
type T = struct{
  a: i8,
  b: i16,
}
type T = variant{left i8}
type T = variant{left i8, right i16}
type T = variant{
  left i8,
}
type T = variant{
  left i8,
  right i16,
}
