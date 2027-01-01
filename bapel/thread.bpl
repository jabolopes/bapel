pub module bapel.thread

imports {
  bapel.collections
  bapel.core
  bapel.region
}

impls {
  "thread_impl.h"
}

extern {
  pub num_cpus: () -> i64

  pub type Scope
  pub type ThreadPool

  impl Scope {
    fn spawn(self: &Self, f: () -> ()) -> ()
  }

  impl ThreadPool {
    fn mk(num_threads: i64) -> ThreadPool
    fn global() -> ThreadPool
    fn run_scope(self: &Self, f: Ptr Scope -> ()) -> ()
    fn parallel_for(self: &Self, count: i64, f: i64 -> ()) -> ()
    fn parallel_map ['r: Region, 'm: Region, 'a, 'b](
      self: &Self,
      dst_reg: RegionHandle 'm,
      items: Ptr (Vec 'r 'a),
      f: RegionHandle 'm -> Ptr 'a -> 'b
    ) -> Vec 'm 'b
  }
}
