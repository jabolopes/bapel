module /* tests/testdata/in/recursive_types.bpl:2 */recursive_types

in "tests/testdata/in/recursive_types.bpl" in lines 4-7
imports {
  /* tests/testdata/in/recursive_types.bpl:5 */bapel.core
  /* tests/testdata/in/recursive_types.bpl:6 */bapel.region
}

/* tests/testdata/in/recursive_types.bpl:10-13 */ pub type Node = struct{val: i64, next: RegionPtr Global Node}

in "tests/testdata/in/recursive_types.bpl" in lines 15-20 pub fn mkNode(v: i64) -> Node {
  struct{val = v, next = RegionPtr::unset [Global, Node] ()}
}

/* tests/testdata/in/recursive_types.bpl:23-26 */ pub type IntList = variant{nil (), cons (i64, RegionPtr Global IntList)}

in "tests/testdata/in/recursive_types.bpl" in lines 28-33 pub fn sumList(l: RegionPtr Global IntList) -> i64 {
  case l.get () {
    nil u -> 0 [i64]
    cons pair -> + (pair.0, sumList pair.1)
}
}

/* tests/testdata/in/recursive_types.bpl:36-39 */ pub type Tree :: ∗ -> ∗ = fun (a) (variant{leaf 'a, branch (RegionPtr Global (Tree 'a), RegionPtr Global (Tree 'a))})

in "tests/testdata/in/recursive_types.bpl" in lines 41-43 pub fn mkLeaf ['a](x: 'a) -> Tree 'a {
  variant{Tree 'a leaf = x}
}

/* tests/testdata/in/recursive_types.bpl:46-52 */ pub type Expr = variant{lit i64, app struct{fun: RegionPtr Global Expr, arg: RegionPtr Global Expr}}

in "tests/testdata/in/recursive_types.bpl" in lines 54-56 pub fn mkApp(f: RegionPtr Global Expr, a: RegionPtr Global Expr) -> Expr {
  variant{Expr app = struct{fun = f, arg = a}}
}
