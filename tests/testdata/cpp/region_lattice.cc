
#include "bapel/core.h"
#include "bapel/region.h"
#include "bapel/stl.h"
#include "region_lattice_private.h"

std::monostate acceptGlobal(const ::Node* p) { return std::monostate(); }

std::monostate acceptAny(const ::Node* p) { return std::monostate(); }

std::monostate testCovariantPtr(const ::Node* sp, const ::Node* gp,
                                ::Node* gmp) {
  acceptGlobal(sp);
  acceptGlobal(gmp);
  {
    std::pmr::monotonic_buffer_resource __arena_rpc(
        bapel::global_region().alloc);
    bapel::Region __reg_rpc(&__arena_rpc);
    bapel::Region* rpc = &__reg_rpc;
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
        bapel::Region* child = &__reg_child;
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
    bapel::Region* rpc = &__reg_rpc;
    {
      return gp;
    }
  };
}

int64_t testRegionPtrOps(const ::Node* rp, ::Node* rmp) {
  if (!(::RegionPtr::is_set<::Node>(rp))) {
    return static_cast<int64_t>(0);
    ;
  };
  if (::RegionMutPtr::is_set<::Node>(rmp)) {
    ::RegionMutPtr::get<::Node>(rmp).val = static_cast<int64_t>(99);
  };
  return ::RegionPtr::get<::Node>(rp).val;
}

std::monostate testRegionJoin(bool cond, const ::Node* sp, const ::Node* gp,
                              ::Node* gmp) {
  {
    std::pmr::monotonic_buffer_resource __arena_rpc(
        bapel::global_region().alloc);
    bapel::Region __reg_rpc(&__arena_rpc);
    bapel::Region* rpc = &__reg_rpc;
    {
      ::Node* p_rpc =
          ::RegionHandle::alloc<::Node>(rpc, {.val = static_cast<int64_t>(7)});
      const ::Node* j1;
      if (cond) {
        j1 = gp;
      } else {
        j1 = p_rpc;
      };
      const ::Node* j2;
      if (cond) {
        j2 = gmp;
      } else {
        j2 = p_rpc;
      };
      const ::Node* j3;
      if (cond) {
        j3 = sp;
      } else {
        j3 = gmp;
      };
      acceptAny(j1);
      acceptAny(j2);
      acceptGlobal(j3);
      return std::monostate();
    }
  };
  return std::monostate();
}
