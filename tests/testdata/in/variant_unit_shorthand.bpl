module variant_unit_shorthand

imports {
  bapel.core
}

pub type Color = variant {
  red,
  green,
  blue,
  rgb (i64, i64, i64)
}

pub fn to_code(c: Color) -> i64 {
  match c {
    red => 1,
    green => 2,
    blue => 3,
    rgb (r, g, b) => r + g + b
  }
}

pub fn unwrap_or(opt: Optional i64, def: i64) -> i64 {
  match opt {
    some x => x,
    none => def
  }
}
