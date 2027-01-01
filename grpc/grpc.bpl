pub module grpc.grpc

imports {
  bapel.core
  bapel.region
}

impls {
  "grpc_impl.h"
}

flags {
  "-lgrpc++"
  "-lgrpc"
  "-lgpr"
  "-labsl_synchronization"
}

pub fn grpc_ok() -> i32 { 0 }
pub fn grpc_invalid_argument() -> i32 { 3 }
pub fn grpc_not_found() -> i32 { 5 }
pub fn grpc_internal() -> i32 { 13 }

pub type UnaryCall ['r: Region, 'req: Type] = struct {
  reg: RegionHandle 'r,
  req: 'req
}

extern {
  pub type GrpcServer ['r: Region]
  impl ['r: Region] (GrpcServer 'r) {
    fn mk(reg: RegionHandle 'r, addr: String) -> GrpcServer 'r
    fn register_unary(
      self: &Self,
      method: String,
      handler: forall ['c: Region] RegionHandle 'c -> String 'c -> (i32, String 'c)
    ) -> ()
    fn start(self: &Self) -> i64
    fn wait(self: &Self) -> ()
    fn shutdown(self: &Self) -> ()
  }

  pub grpc_call_unary: forall ['r: Region] (RegionHandle 'r, String, String, String) -> (i32, String 'r)
}
