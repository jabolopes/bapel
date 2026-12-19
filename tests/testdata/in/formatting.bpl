module formatting

imports {
  bapel.core
  bapel.format
  bapel.region
}

pub type Point = struct {
  x: i64,
  y: i64
}

impl Formatter for Point {
  fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
    if spec == "pos" {
      w.write_str "Point(";
    } else {
      w.write_str "(";
    }
    self.x.format (w, "");
    w.write_str ", ";
    self.y.format (w, "");
    w.write_str ")";
  }
}

pub fn test_formatting() -> i64 {
  region r : Global {
    let sb = StringBuilder::mk r;
    let s: String Static = "hello";
    s.format (&sb, "");
    sb.write_char ' ';
    let n: i64 = 255;
    n.format (&sb, "");
    sb.write_str " 0x";
    n.format (&sb, "x");
    sb.write_str " 0X";
    n.format (&sb, "X");
    sb.write_str " ";
    let b: bool = true;
    b.format (&sb, "unknown_spec");
    sb.write_str " ";
    let p: Point = struct { x = 3, y = 4 };
    p.format (&sb, "");
    sb.write_str " ";
    p.format (&sb, "pos");

    let out = Stdout::mk ();
    p.format (&out, "pos");
    out.write_char '\n';

    // format (w, "...") interpolation with specs, expressions, and escaped braces
    format (&sb, " | {s} {n} 0x{n:x} 0X{n:X} {b:unknown} {p} {p:pos} {{ok}} sum={p.x + p.y}");
    format (&out, "Point={p:pos}\n");

    let frozen = sb.freeze ();
    frozen.size ()
  }
}
