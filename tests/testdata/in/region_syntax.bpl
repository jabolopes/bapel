// @skip-stage: infer, typecheck, cpp_codegen, cpp_compile
module region_syntax

pub type Node = struct {
  val: i64
}

pub type Box ['r: Region, 't] = struct {
  ptr: 'r.Ptr 't,
  mut_ptr: 'r.MutPtr 't
}

fn readNode ['r: Region](p: 'r.Ptr Node) -> i64 {
  42
}

fn withRegion() -> i64 {
  region rpc : global {
    let x: i64 = 1;
    x
  }
}
