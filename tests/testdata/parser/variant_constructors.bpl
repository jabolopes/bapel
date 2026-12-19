module /* tests/testdata/in/variant_constructors.bpl:1 */variant_constructors

in "tests/testdata/in/variant_constructors.bpl" in lines 3-5
imports {
  /* tests/testdata/in/variant_constructors.bpl:4 */bapel.core
}

/* tests/testdata/in/variant_constructors.bpl:7-11 */ pub type Color = variant{red (), green (), rgb (i32, i32, i32)}

/* tests/testdata/in/variant_constructors.bpl:13-16 */ pub type MyOption :: ∗ -> ∗ = fun (a) (variant{none (), some 'a})

in "tests/testdata/in/variant_constructors.bpl" in lines 18-20 pub fn make_red() -> Color {
  Color::red ()
}

in "tests/testdata/in/variant_constructors.bpl" in lines 22-24 pub fn make_rgb(r: i32, g: i32, b: i32) -> Color {
  Color::rgb (r, g, b)
}

in "tests/testdata/in/variant_constructors.bpl" in lines 26-28 pub fn make_none() -> MyOption i64 {
  MyOption::none [i64] ()
}

in "tests/testdata/in/variant_constructors.bpl" in lines 30-32 pub fn make_some(x: i64) -> MyOption i64 {
  MyOption::some [i64] x
}

in "tests/testdata/in/variant_constructors.bpl" in lines 34-36 pub fn make_error_code() -> ErrorCode {
  ErrorCode::not_found ()
}
