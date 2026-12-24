module /* tests/testdata/in/variant_unit_shorthand.bpl:1 */variant_unit_shorthand

in "tests/testdata/in/variant_unit_shorthand.bpl" in lines 3-5
imports {
  /* tests/testdata/in/variant_unit_shorthand.bpl:4 */bapel.core
}

/* tests/testdata/in/variant_unit_shorthand.bpl:7-12 */ pub type Color = variant{red (), green (), blue (), rgb (i64, i64, i64)}

in "tests/testdata/in/variant_unit_shorthand.bpl" in lines 14-21 pub fn to_code(c: Color) -> i64 {
  case c {
    red _ -> 1
    green _ -> 2
    blue _ -> 3
    rgb (r, g, b) -> + (+ (r, g), b)
}
}

in "tests/testdata/in/variant_unit_shorthand.bpl" in lines 23-28 pub fn unwrap_or(opt: Optional i64, def: i64) -> i64 {
  case opt {
    some x -> x
    none _ -> def
}
}
