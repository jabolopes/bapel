module /* tests/testdata/in/formatting.bpl:1 */formatting

in "tests/testdata/in/formatting.bpl" in lines 3-7
imports {
  /* tests/testdata/in/formatting.bpl:4 */bapel.core
  /* tests/testdata/in/formatting.bpl:5 */bapel.format
  /* tests/testdata/in/formatting.bpl:6 */bapel.region
}

/* tests/testdata/in/formatting.bpl:9-12 */ pub type Point = struct{x: i64, y: i64}

in "tests/testdata/in/formatting.bpl" in lines 14-26 impl Formatter for Point {
  in "tests/testdata/in/formatting.bpl" in lines 15-25 fn format ['W: Writer](self: Ptr Self, w: Ptr 'W, spec: String Static) -> () {
  ifelse (== (spec, "pos"), {
  w.write_str "Point("
  ()
}, {
  w.write_str "("
  ()
})
  self.x.format (w, "")
  w.write_str ", "
  self.y.format (w, "")
  w.write_str ")"
  ()
}
}

in "tests/testdata/in/formatting.bpl" in lines 28-60 pub fn test_formatting() -> i64 {
  region r : Global {
  let sb = StringBuilder::mk r
  let s: String Static = "hello"
  s.format (Ptr::mk sb, "")
  sb.write_char ' '
  let n: i64 = 255
  n.format (Ptr::mk sb, "")
  sb.write_str " 0x"
  n.format (Ptr::mk sb, "x")
  sb.write_str " 0X"
  n.format (Ptr::mk sb, "X")
  sb.write_str " "
  let b: bool = true
  b.format (Ptr::mk sb, "unknown_spec")
  sb.write_str " "
  let p: Point = struct{x = 3, y = 4}
  p.format (Ptr::mk sb, "")
  sb.write_str " "
  p.format (Ptr::mk sb, "pos")
  let out = Stdout::mk ()
  p.format (Ptr::mk out, "pos")
  out.write_char '\n'
  format (Ptr::mk sb, " | {s} {n} 0x{n:x} 0X{n:X} {b:unknown} {p} {p:pos} {ok} sum={+ (p.x, p.y)}")
  format (Ptr::mk out, "Point={p:pos}\n")
  let frozen = sb.freeze ()
  frozen.size ()
}
}
