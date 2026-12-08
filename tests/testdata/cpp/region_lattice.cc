
#include "bapel/region.h"
#include "region_lattice_private.h"

std::monostate acceptGlobal(const ::Node* p) { return std::monostate(); }

std::monostate testCovariantPtr(const ::Node* sp, const ::Node* gp,
                                ::Node* gmp) {
  acceptGlobal(sp);
  acceptGlobal(gmp);
  {
    std::pmr::monotonic_buffer_resource __arena_rpc(
        bapel::global_region().alloc);
    bapel::Region __reg_rpc(&__arena_rpc);
    {
      const ::Node* p1 = sp;
      const ::Node* p2 = gp;
      const ::Node* p3 = gmp;
      acceptAny(p1);
      acceptAny(p2);
      acceptAny(p3);
      {
        std::pmr::monotonic_buffer_resource __arena_child(__reg_rpc.alloc);
        bapel::Region __reg_child(&__arena_child);
        {
          const ::Node* p4 = p1;
          return acceptAny(p4);
        }
      };
    }
  };
  return std::monostate();
}

const ::Node* testNonEscapingReturn(const ::Node* gp) {
  {
    std::pmr::monotonic_buffer_resource __arena_rpc(
        bapel::global_region().alloc);
    bapel::Region __reg_rpc(&__arena_rpc);
    {
      return gp;
    }
  };
}
