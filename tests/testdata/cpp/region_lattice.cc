
#include "bapel/collections.h"
#include "bapel/core.h"
#include "bapel/region.h"
#include "region_lattice_private.h"

namespace modules::region_lattice::internal {
std::monostate acceptGlobal(const ::modules::region_lattice::Node* p) {
  return std::monostate();
}

}  // namespace modules::region_lattice::internal
namespace modules::region_lattice::internal {
std::monostate acceptAny(const ::modules::region_lattice::Node* p) {
  return std::monostate();
}

}  // namespace modules::region_lattice::internal
namespace modules::region_lattice::internal {
std::monostate testCovariantPtr(const ::modules::region_lattice::Node* sp,
                                const ::modules::region_lattice::Node* gp,
                                ::modules::region_lattice::Node* gmp) {
  ::modules::region_lattice::internal::acceptGlobal(sp);
  ::modules::region_lattice::internal::acceptGlobal(gmp);
  {
    std::pmr::monotonic_buffer_resource __arena_rpc(
        bapel::global_region().alloc);
    bapel::Region __reg_rpc(&__arena_rpc);
    bapel::Region* rpc = &__reg_rpc;
    {
      const ::modules::region_lattice::Node* p1 = sp;
      const ::modules::region_lattice::Node* p2 = gp;
      const ::modules::region_lattice::Node* p3 = gmp;
      ::modules::region_lattice::internal::acceptAny(p1);
      ::modules::region_lattice::internal::acceptAny(p2);
      ::modules::region_lattice::internal::acceptAny(p3);
      {
        std::pmr::monotonic_buffer_resource __arena_child(__reg_rpc.alloc);
        bapel::Region __reg_child(&__arena_child);
        bapel::Region* child = &__reg_child;
        {
          const ::modules::region_lattice::Node* p4 = p1;
          return ::modules::region_lattice::internal::acceptAny(p4);
        }
      };
    }
  };
  return std::monostate();
}

}  // namespace modules::region_lattice::internal
namespace modules::region_lattice::internal {
const ::modules::region_lattice::Node* testNonEscapingReturn(
    const ::modules::region_lattice::Node* gp) {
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

}  // namespace modules::region_lattice::internal
namespace modules::region_lattice::internal {
int64_t testRegionPtrOps(const ::modules::region_lattice::Node* rp,
                         ::modules::region_lattice::Node* rmp) {
  if (!(::RegionPtr::is_set<::modules::region_lattice::Node>(rp))) {
    return static_cast<int64_t>(0);
    ;
  };
  if (::RegionMutPtr::is_set<::modules::region_lattice::Node>(rmp)) {
    ::RegionMutPtr::get<::modules::region_lattice::Node>(rmp).val =
        static_cast<int64_t>(99);
  };
  return ::RegionPtr::get<::modules::region_lattice::Node>(rp).val;
}

}  // namespace modules::region_lattice::internal
namespace modules::region_lattice::internal {
std::monostate testRegionJoin(bool cond,
                              const ::modules::region_lattice::Node* sp,
                              const ::modules::region_lattice::Node* gp,
                              ::modules::region_lattice::Node* gmp) {
  {
    std::pmr::monotonic_buffer_resource __arena_rpc(
        bapel::global_region().alloc);
    bapel::Region __reg_rpc(&__arena_rpc);
    bapel::Region* rpc = &__reg_rpc;
    {
      ::modules::region_lattice::Node* p_rpc =
          ::RegionHandle::alloc<::modules::region_lattice::Node>(
              rpc, {.val = static_cast<int64_t>(7)});
      const ::modules::region_lattice::Node* j1;
      if (cond) {
        j1 = gp;
      } else {
        j1 = p_rpc;
      };
      const ::modules::region_lattice::Node* j2;
      if (cond) {
        j2 = gmp;
      } else {
        j2 = p_rpc;
      };
      const ::modules::region_lattice::Node* j3;
      if (cond) {
        j3 = sp;
      } else {
        j3 = gmp;
      };
      ::modules::region_lattice::internal::acceptAny(j1);
      ::modules::region_lattice::internal::acceptAny(j2);
      ::modules::region_lattice::internal::acceptGlobal(j3);
      return std::monostate();
    }
  };
  return std::monostate();
}

}  // namespace modules::region_lattice::internal
namespace modules::region_lattice::internal {
int64_t acceptSlice(::modules::bapel_collections::Slice<int64_t> s) {
  return ::modules::bapel_collections::inherents::Slice::size<int64_t>(s);
}

}  // namespace modules::region_lattice::internal
namespace modules::region_lattice::internal {
int64_t acceptStr(::modules::bapel_core::String s) {
  return ::modules::bapel_core::inherents::String::size(s);
}

}  // namespace modules::region_lattice::internal
namespace modules::region_lattice::internal {
int64_t testCovariantSliceAndString(
    bool cond, ::modules::bapel_collections::Slice<int64_t> gs,
    ::modules::bapel_core::String gstr) {
  {
    std::pmr::monotonic_buffer_resource __arena_rpc(
        bapel::global_region().alloc);
    bapel::Region __reg_rpc(&__arena_rpc);
    bapel::Region* rpc = &__reg_rpc;
    {
      ::modules::bapel_collections::Vec<int64_t> v =
          ::modules::bapel_collections::inherents::Vec::mk<int64_t>(rpc);
      ::modules::bapel_collections::inherents::Vec::push<int64_t>(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Vec<int64_t>>::mk(v),
          static_cast<int64_t>(42));
      ::modules::bapel_collections::MutSlice<int64_t> ms =
          ::modules::bapel_collections::inherents::Vec::as_mut_slice<int64_t>(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_collections::Vec<int64_t>>::mk(v));
      ::modules::bapel_collections::Slice<int64_t> s1 = ms;
      ::modules::bapel_collections::Slice<int64_t> s2 = gs;
      ::modules::bapel_core::String rs1 = gstr;
      ::modules::bapel_core::String rs2 =
          ::RegionHandle::copy_string(rpc, "hi");
      ::modules::bapel_collections::Slice<int64_t> js;
      if (cond) {
        js = gs;
      } else {
        js = ms;
      };
      ::modules::bapel_core::String jstr;
      if (cond) {
        jstr = gstr;
      } else {
        jstr = rs2;
      };
      return ((((::modules::region_lattice::internal::acceptSlice(s1)) +
                (::modules::region_lattice::internal::acceptSlice(s2))) +
               (::modules::region_lattice::internal::acceptSlice(js))) +
              (::modules::region_lattice::internal::acceptStr(rs1))) +
             (::modules::region_lattice::internal::acceptStr(jstr));
    }
  };
}

}  // namespace modules::region_lattice::internal
