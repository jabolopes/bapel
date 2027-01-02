module /* tests/testdata/in/recursive_types.bpl:2 */recursive_types

in "tests/testdata/in/recursive_types.bpl" in lines 4-6
imports {
  /* tests/testdata/in/recursive_types.bpl:5 */bapel.region
}

/* tests/testdata/in/recursive_types.bpl:9-12 */ pub type Node = struct{val: i64, next: RegionPtr Global Node}

in "tests/testdata/in/recursive_types.bpl" in lines 14-19 pub fn mkNode(v: i64) -> Node {
  struct{val = v, next = RegionPtr.unset [Global, Node] ()}
}

/* tests/testdata/in/recursive_types.bpl:22-25 */ pub type IntList = variant{nil (), cons (i64, RegionPtr Global IntList)}

in "tests/testdata/in/recursive_types.bpl" in lines 27-32 pub fn sumList(l: RegionPtr Global IntList) -> i64 {
  case l.get () {
    nil u -> 0 [i64]
    cons pair -> + (pair.0, sumList pair.1)
}
}

/* tests/testdata/in/recursive_types.bpl:35-38 */ pub type Tree :: ∗ -> ∗ = fun (a) (variant{leaf 'a, branch (RegionPtr Global (Tree 'a), RegionPtr Global (Tree 'a))})

in "tests/testdata/in/recursive_types.bpl" in lines 40-42 pub fn mkLeaf ['a](x: 'a) -> Tree 'a {
  variant{Tree 'a leaf = x}
}

/* tests/testdata/in/recursive_types.bpl:45-51 */ pub type Expr = variant{lit i64, app struct{fun: RegionPtr Global Expr, arg: RegionPtr Global Expr}}

in "tests/testdata/in/recursive_types.bpl" in lines 53-55 pub fn mkApp(f: RegionPtr Global Expr, a: RegionPtr Global Expr) -> Expr {
  variant{Expr app = struct{fun = f, arg = a}}
}
