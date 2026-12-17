
#include "blocks_private.h"

namespace modules::blocks::internal {
std::monostate blocks1() {
  {
    std::monostate();
  };
  {
    {
      std::monostate();
    };
    {
      std::monostate();
    };
  };
  return std::monostate();
}

}  // namespace modules::blocks::internal
namespace modules::blocks::internal {
std::monostate blocks2() {
  {
    std::monostate();
  };
  {
    {
      std::monostate();
    };
    {
      return std::monostate();
    };
  };
  return std::monostate();
}

}  // namespace modules::blocks::internal
