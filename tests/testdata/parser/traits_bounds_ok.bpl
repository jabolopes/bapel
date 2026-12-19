module /* tests/testdata/in/traits_bounds_ok.bpl:1 */traits_bounds_ok

in "tests/testdata/in/traits_bounds_ok.bpl" in lines 3-6
impls {
  /* tests/testdata/in/traits_bounds_ok.bpl:4 */ "ptr.h"
  /* tests/testdata/in/traits_bounds_ok.bpl:5 */ "vector.h"
}

/* tests/testdata/in/traits_bounds_ok.bpl:8 */ pub Ptr::mk: forall ['a] 'a -> Ptr 'a

/* tests/testdata/in/traits_bounds_ok.bpl:9 */ pub Ptr::get: forall ['a] Ptr 'a -> 'a

/* tests/testdata/in/traits_bounds_ok.bpl:10 */ pub vector_get: forall ['a] (Ptr (Vector 'a), i64) -> 'a

/* tests/testdata/in/traits_bounds_ok.bpl:14 */ pub type Ptr :: ∗ -> ∗

in "tests/testdata/in/traits_bounds_ok.bpl" in lines 16-18 pub trait Size {
  in "tests/testdata/in/traits_bounds_ok.bpl" in line 17 fn size(s: Ptr Self) -> i64
}

/* tests/testdata/in/traits_bounds_ok.bpl:21 */ pub type Vector :: ∗ -> ∗

in "tests/testdata/in/traits_bounds_ok.bpl" in lines 23-27 impl ['a] Size for Vector 'a {
  in "tests/testdata/in/traits_bounds_ok.bpl" in lines 24-26 fn size(v: Ptr Self) -> i64 {
  0
}
}

/* tests/testdata/in/traits_bounds_ok.bpl:30-33 */ pub type Point = struct{x: i64, y: i64}

in "tests/testdata/in/traits_bounds_ok.bpl" in lines 35-39 impl Size for Point {
  in "tests/testdata/in/traits_bounds_ok.bpl" in lines 36-38 fn size(p: Ptr Self) -> i64 {
  + (Ptr::get p.x, Ptr::get p.y)
}
}

/* tests/testdata/in/traits_bounds_ok.bpl:42-45 */ pub type Node = struct{val: i64, next: Ptr Node}

in "tests/testdata/in/traits_bounds_ok.bpl" in lines 47-51 impl Size for Node {
  in "tests/testdata/in/traits_bounds_ok.bpl" in lines 48-50 fn size(n: Ptr Self) -> i64 {
  Ptr::get n.val
}
}

/* tests/testdata/in/traits_bounds_ok.bpl:54-57 */ pub type Color = variant{red (), green ()}

in "tests/testdata/in/traits_bounds_ok.bpl" in lines 59-66 impl Size for Color {
  in "tests/testdata/in/traits_bounds_ok.bpl" in lines 60-65 fn size(c: Ptr Self) -> i64 {
  case Ptr::get c {
    red u -> 1
    _ -> 2
}
}
}

/* tests/testdata/in/traits_bounds_ok.bpl:69-72 */ pub type IntList = variant{nil (), cons (i64, Ptr IntList)}

in "tests/testdata/in/traits_bounds_ok.bpl" in lines 74-81 impl Size for IntList {
  in "tests/testdata/in/traits_bounds_ok.bpl" in lines 75-80 fn size(l: Ptr Self) -> i64 {
  case Ptr::get l {
    nil u -> 0
    cons pair -> pair.0
}
}
}

in "tests/testdata/in/traits_bounds_ok.bpl" in lines 83-85 pub fn print_size ['t: Size](x: Ptr 't) -> i64 {
  Size::size x
}

in "tests/testdata/in/traits_bounds_ok.bpl" in lines 87-89 pub fn print_size_dot ['t: Size](x: Ptr 't) -> i64 {
  x.size ()
}

in "tests/testdata/in/traits_bounds_ok.bpl" in lines 91-93 pub fn test_vector(v: Ptr (Vector i64)) -> i64 {
  + (print_size [Vector i64] v, print_size_dot [Vector i64] v)
}

in "tests/testdata/in/traits_bounds_ok.bpl" in lines 95-98 pub fn test_point() -> i64 {
  let p: Point = struct{x = 10, y = 32}
  + (print_size [Point] (Ptr::mk p), print_size_dot [Point] (Ptr::mk p))
}

in "tests/testdata/in/traits_bounds_ok.bpl" in lines 100-102 pub fn test_node(n: Ptr Node) -> i64 {
  print_size [Node] n
}

in "tests/testdata/in/traits_bounds_ok.bpl" in lines 104-107 pub fn test_color() -> i64 {
  let c: Color = variant{Color red = ()}
  print_size [Color] (Ptr::mk c)
}

in "tests/testdata/in/traits_bounds_ok.bpl" in lines 109-111 pub fn test_int_list(l: Ptr IntList) -> i64 {
  print_size [IntList] l
}
