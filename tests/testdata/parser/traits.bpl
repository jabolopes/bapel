module /* tests/testdata/in/traits.bpl:1 */traits

in "tests/testdata/in/traits.bpl" in lines 3-6
impls {
  /* tests/testdata/in/traits.bpl:4 */ "ptr.h"
  /* tests/testdata/in/traits.bpl:5 */ "vector.h"
}

/* tests/testdata/in/traits.bpl:8 */ pub Ptr::mk: forall ['a] 'a -> Ptr 'a

/* tests/testdata/in/traits.bpl:9 */ pub Ptr::get: forall ['a] Ptr 'a -> 'a

/* tests/testdata/in/traits.bpl:10 */ pub vector_get: forall ['a] (Ptr (Vector 'a), i64) -> 'a

/* tests/testdata/in/traits.bpl:14 */ pub type Ptr :: ∗ -> ∗

in "tests/testdata/in/traits.bpl" in lines 16-18 pub trait Size {
  in "tests/testdata/in/traits.bpl" in line 17 fn size(s: Ptr Self) -> i64
}

in "tests/testdata/in/traits.bpl" in lines 20-22 pub trait Add {
  in "tests/testdata/in/traits.bpl" in line 21 fn add(a: Ptr Self, b: Ptr Self) -> i64
}

in "tests/testdata/in/traits.bpl" in lines 24-26 pub trait Indexable ['elem] {
  in "tests/testdata/in/traits.bpl" in line 25 fn get(v: Ptr Self, index: i64) -> 'elem
}

/* tests/testdata/in/traits.bpl:29 */ pub type Vector :: ∗ -> ∗

in "tests/testdata/in/traits.bpl" in lines 31-35 impl ['a] Indexable 'a for Vector 'a {
  in "tests/testdata/in/traits.bpl" in lines 32-34 fn get(v: Ptr Self, index: i64) -> 'a {
  vector_get (v, index)
}
}

/* tests/testdata/in/traits.bpl:38-41 */ pub type Point = struct{x: i64, y: i64}

in "tests/testdata/in/traits.bpl" in lines 43-47 impl Size for Point {
  in "tests/testdata/in/traits.bpl" in lines 44-46 fn size(p: Ptr Self) -> i64 {
  + (Ptr::get p.x, Ptr::get p.y)
}
}

in "tests/testdata/in/traits.bpl" in lines 49-53 impl Add for Point {
  in "tests/testdata/in/traits.bpl" in lines 50-52 fn add(a: Ptr Self, b: Ptr Self) -> i64 {
  + (+ (+ (Ptr::get a.x, Ptr::get a.y), Ptr::get b.x), Ptr::get b.y)
}
}

in "tests/testdata/in/traits.bpl" in lines 55-57 pub fn make_point(x: i64, y: i64) -> Point {
  struct{x = x, y = y}
}

/* tests/testdata/in/traits.bpl:60-63 */ pub type Node = struct{val: i64, next: Ptr Node}

in "tests/testdata/in/traits.bpl" in lines 65-69 impl Size for Node {
  in "tests/testdata/in/traits.bpl" in lines 66-68 fn size(n: Ptr Self) -> i64 {
  + (Ptr::get n.val, Size::size Ptr::get n.next)
}
}

/* tests/testdata/in/traits.bpl:72-75 */ pub type Color = variant{red (), green ()}

in "tests/testdata/in/traits.bpl" in lines 77-84 impl Size for Color {
  in "tests/testdata/in/traits.bpl" in lines 78-83 fn size(c: Ptr Self) -> i64 {
  case Ptr::get c {
    red u -> 1
    _ -> 2
}
}
}

/* tests/testdata/in/traits.bpl:87-90 */ pub type IntList = variant{nil (), cons (i64, Ptr IntList)}

in "tests/testdata/in/traits.bpl" in lines 92-99 impl Size for IntList {
  in "tests/testdata/in/traits.bpl" in lines 93-98 fn size(l: Ptr Self) -> i64 {
  case Ptr::get l {
    nil u -> 0
    cons pair -> + (pair.0, Size::size pair.1)
}
}
}

in "tests/testdata/in/traits.bpl" in lines 101-105 pub fn test_vector(v: Ptr (Vector i64)) -> i64 {
  let a: i64 = v.get 0
  let b: i64 = Indexable::get (v, 1)
  + (a, b)
}

in "tests/testdata/in/traits.bpl" in lines 107-119 pub fn test_point() -> i64 {
  let tmp: i64 = make_point (1, 2).size ()
  let p: Point = make_point (3, 4)
  let p2: Point = make_point (5, 6)
  let a: i64 = p.size ()
  let b: i64 = p.size
  let ref_p: Ptr Point = Ptr::mk p
  let c: i64 = ref_p.size ()
  let d: i64 = ref_p.size
  let e: i64 = Size::size (Ptr::mk p)
  let f: i64 = p.add (Ptr::mk p2)
  + (+ (+ (+ (+ (+ (tmp, a), b), c), d), e), f)
}

in "tests/testdata/in/traits.bpl" in lines 121-126 pub fn test_node(n: Ptr Node) -> i64 {
  let a: i64 = n.size ()
  let b: i64 = n.size
  let c: i64 = Size::size n
  + (+ (a, b), c)
}

in "tests/testdata/in/traits.bpl" in lines 128-137 pub fn test_color() -> i64 {
  let col: Color = variant{Color red = ()}
  let a: i64 = col.size ()
  let b: i64 = col.size
  let ref_col: Ptr Color = Ptr::mk col
  let c: i64 = ref_col.size ()
  let d: i64 = ref_col.size
  let e: i64 = Size::size (Ptr::mk col)
  + (+ (+ (+ (a, b), c), d), e)
}

in "tests/testdata/in/traits.bpl" in lines 139-147 pub fn test_int_list(l: Ptr IntList) -> i64 {
  let empty: IntList = variant{IntList nil = ()}
  let a: i64 = empty.size ()
  let b: i64 = empty.size
  let c: i64 = l.size ()
  let d: i64 = l.size
  let e: i64 = Size::size l
  + (+ (+ (+ (a, b), c), d), e)
}
