
#include "lambda.h"

namespace modules::lambda::internal {
int8_t lambda() {
  std::function<int8_t(int8_t)> add = [=](int8_t x) mutable {
    return (x) + (static_cast<int8_t>(1));
  };
  return add(static_cast<int8_t>(2));
}

}  // namespace modules::lambda::internal
namespace modules::lambda {
int8_t lambda2() {
  std::function<int8_t(int8_t)> add = [=](int8_t x) mutable {
    return (x) + (static_cast<int8_t>(1));
  };
  return add(static_cast<int8_t>(2));
}

}  // namespace modules::lambda
namespace modules::lambda {
int8_t lambda3() {
  std::function<int32_t(int32_t)> add = [=](int32_t x) mutable {
    if ((x) > (static_cast<int32_t>(0))) {
      return static_cast<int32_t>(0);
      ;
    };
    return static_cast<int32_t>(1);
  };
  std::function<int32_t(int32_t)> add2 = [=](int32_t x) mutable {
    if ((x) > (static_cast<int32_t>(0))) {
      return static_cast<int32_t>(0);
      ;
    };
    return static_cast<int32_t>(1);
  };
  return static_cast<int8_t>(0);
}

}  // namespace modules::lambda
