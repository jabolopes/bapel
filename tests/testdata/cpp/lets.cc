
#include "lets.h"

namespace modules::lets::internal {
std::monostate lets() {
  int64_t x = static_cast<int64_t>(0);
  std::function<int64_t(int64_t)> f1 = [=](int64_t z) mutable { return z; };
  std::function<int64_t(int64_t)> f1t = [=](int64_t z) mutable { return z; };
  auto f2 = [=]<typename __bpl_T_a>(__bpl_T_a z) mutable { return z; };
  auto f2t = [=]<typename __bpl_T_a>(__bpl_T_a x) mutable { return x; };
  int64_t v1 = f1(static_cast<int64_t>(0));
  int64_t v1t = f1(static_cast<int64_t>(0));
  int64_t v2 = ::modules::lets::internal::id<int64_t>(static_cast<int64_t>(0));
  int64_t v2t = ::modules::lets::internal::id<int64_t>(static_cast<int64_t>(0));
  std::monostate v3;
  {
    v3 = std::monostate();
  };
  std::monostate v3t;
  {
    v3t = std::monostate();
  };
  int64_t v4t = static_cast<int64_t>(0);
  bool v5;
  if (true) {
    v5 = false;
  } else {
    v5 = true;
  };
  bool v5t;
  if (true) {
    v5t = false;
  } else {
    v5t = true;
  };
  ::modules::lets::internal::V v6 = ::modules::lets::internal::V(
      std::in_place_index<0>, static_cast<int64_t>(0));
  ::modules::lets::internal::V v6t = ::modules::lets::internal::V(
      std::in_place_index<0>, static_cast<int64_t>(0));
  return std::monostate();
}

}  // namespace modules::lets::internal
namespace modules::lets::inherents {
::modules::lets::internal::V V::x(int64_t val) {
  return ::modules::lets::internal::V(std::in_place_index<0>, val);
}

}  // namespace modules::lets::inherents