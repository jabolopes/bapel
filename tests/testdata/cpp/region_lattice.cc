
#include "region_lattice.h"

#include "bapel/collections.h"
#include "bapel/core.h"
#include "bapel/region.h"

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
    bapel::ArenaRegion __arena_rpc("rpc", &bapel::global_region());
    bapel::Region* rpc = &__arena_rpc.region;
    {
      const ::modules::region_lattice::Node* p1 = sp;
      const ::modules::region_lattice::Node* p2 = gp;
      const ::modules::region_lattice::Node* p3 = gmp;
      ::modules::region_lattice::internal::acceptAny(p1);
      ::modules::region_lattice::internal::acceptAny(p2);
      ::modules::region_lattice::internal::acceptAny(p3);
      {
        bapel::ArenaRegion __arena_child("child", rpc);
        bapel::Region* child = &__arena_child.region;
        {
          const ::modules::region_lattice::Node* p4 = p1;
          ::modules::region_lattice::internal::acceptAny(p4);
          std::monostate();
        }
      };
      std::monostate();
    }
  };
  return std::monostate();
}

}  // namespace modules::region_lattice::internal
namespace modules::region_lattice::internal {
const ::modules::region_lattice::Node* testNonEscapingReturn(
    const ::modules::region_lattice::Node* gp) {
  {
    bapel::ArenaRegion __arena_rpc("rpc", &bapel::global_region());
    bapel::Region* rpc = &__arena_rpc.region;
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
    std::monostate();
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
    bapel::ArenaRegion __arena_rpc("rpc", &bapel::global_region());
    bapel::Region* rpc = &__arena_rpc.region;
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
      const ::modules::region_lattice::Node* j1_inferred;
      if (cond) {
        j1_inferred = gp;
      } else {
        j1_inferred = p_rpc;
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
      ::modules::region_lattice::internal::acceptAny(j1_inferred);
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
  return ::modules::bapel_collections::inherents::Slice<int64_t>::size(s);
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
    bapel::ArenaRegion __arena_rpc("rpc", &bapel::global_region());
    bapel::Region* rpc = &__arena_rpc.region;
    {
      ::modules::bapel_collections::Vec<int64_t> v =
          ::modules::bapel_collections::inherents::Vec<int64_t>::mk(rpc);
      ::modules::bapel_collections::inherents::Vec<int64_t>::push(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Vec<int64_t>>::mk(v),
          static_cast<int64_t>(42));
      ::modules::bapel_collections::MutSlice<int64_t> ms =
          ::modules::bapel_collections::inherents::Vec<int64_t>::as_mut_slice(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_collections::Vec<int64_t>>::mk(v));
      ::modules::bapel_collections::Slice<int64_t> s1 = ms;
      ::modules::bapel_collections::Slice<int64_t> s2 = gs;
      ::modules::bapel_core::String rs1 = gstr;
      ::modules::bapel_core::String rs2 =
          ::modules::bapel_core::inherents::String::clone_into("hi", rpc);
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
      return ::modules::bapel_core::traits::Numeric<int64_t>::add(
          ::modules::bapel_core::traits::Numeric<int64_t>::add(
              ::modules::bapel_core::traits::Numeric<int64_t>::add(
                  ::modules::bapel_core::traits::Numeric<int64_t>::add(
                      ::modules::region_lattice::internal::acceptSlice(s1),
                      ::modules::region_lattice::internal::acceptSlice(s2)),
                  ::modules::region_lattice::internal::acceptSlice(js)),
              ::modules::region_lattice::internal::acceptStr(rs1)),
          ::modules::region_lattice::internal::acceptStr(jstr));
    }
  };
}

}  // namespace modules::region_lattice::internal
