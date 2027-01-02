module variant_constructors

imports {
  bapel.core
  bapel.error
}

pub type Color = variant {
  red (),
  green (),
  rgb (i32, i32, i32)
}

pub type MyOption ['a] = variant {
  none (),
  some 'a
}

pub fn make_red() -> Color {
  Color.red ()
}

pub fn make_rgb(r: i32, g: i32, b: i32) -> Color {
  Color.rgb (r, g, b)
}

pub fn make_none() -> MyOption i64 {
  MyOption.none [i64] ()
}

pub fn make_some(x: i64) -> MyOption i64 {
  MyOption.some [i64] x
}

pub fn make_error_code() -> ErrorCode {
  ErrorCode.not_found ()
}
