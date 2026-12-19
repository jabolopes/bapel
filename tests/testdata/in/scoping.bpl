module scoping

pub type Opt ['a] = variant {
  none (),
  some 'a
}

pub fn nested_block_shadow() -> i64 {
  let x: i64 = 10;
  let b: bool = {
    let x: bool = true;
    x
  };
  if b { x + 1 } else { x }
}

pub fn sibling_blocks() -> i64 {
  let a: i64 = {
    let y: i64 = 5;
    y
  };
  let b: bool = {
    let y: bool = true;
    y
  };
  if b { a } else { 0 }
}

pub fn lambda_shadow() -> i64 {
  let x: i64 = 42;
  let f: bool -> bool = fn (x: bool) { x };
  if f true { x } else { 0 }
}

pub fn match_arm_shadow(o: Opt bool) -> i64 {
  let v: i64 = 7;
  let b: bool = match o {
    none _ => false,
    some v => v
  };
  if b { v } else { 0 }
}
