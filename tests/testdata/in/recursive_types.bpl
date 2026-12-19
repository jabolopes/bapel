// @skip-stage: cpp_compile
module recursive_types

imports {
  bapel.core
  bapel.region
}

/* Self-recursive struct */
pub type Node = struct {
  val: i64,
  next: RegionPtr Global Node
}

pub fn mkNode(v: i64) -> Node {
  struct {
    val = v,
    next = RegionPtr::unset [Global, Node] ()
  }
}

/* Self-recursive variant */
pub type IntList = variant {
  nil (),
  cons (i64, RegionPtr Global IntList)
}

pub fn sumList(l: RegionPtr Global IntList) -> i64 {
  match l.get () {
    nil u => 0 [i64],
    cons pair => pair.0 + sumList pair.1
  }
}

/* Generic self-recursive variant */
pub type Tree ['a] = variant {
  leaf 'a,
  branch (RegionPtr Global (Tree 'a), RegionPtr Global (Tree 'a))
}

pub fn mkLeaf['a](x: 'a) -> Tree 'a {
  variant { (Tree 'a) leaf = x }
}

/* Self-recursive variant with inline anonymous struct */
pub type Expr = variant {
  lit i64,
  app struct {
    fun: RegionPtr Global Expr,
    arg: RegionPtr Global Expr
  }
}

pub fn mkApp(f: RegionPtr Global Expr, a: RegionPtr Global Expr) -> Expr {
  variant { Expr app = struct { fun = f, arg = a } }
}
