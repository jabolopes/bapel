
#include "conditionals.h"

#include "bapel/core.h"

namespace modules::conditionals::internal {
std::monostate conditionals() {
  true;
  false;
  if (true) {
    true;
    std::monostate();
  };
  if (!(true)) {
    false;
    std::monostate();
  };
  if ((true) == (false)) {
    false;
    std::monostate();
  };
  bool v1;
  if ((true) == (false)) {
    v1 = false;
  } else {
    v1 = true;
  };
  if ((true) == (false)) {
    false;
  } else if ((false) == (true)) {
    true;
  } else {
    false;
  };
  bool v2;
  if ((true) == (false)) {
    v2 = false;
  } else if ((false) == (true)) {
    v2 = true;
  } else {
    v2 = false;
  };
  if ((true) == (false)) {
    false;
  } else if ((false) == (true)) {
    true;
  } else {
    false;
  };
  bool v3;
  if ((true) == (false)) {
    v3 = false;
  } else if ((false) == (true)) {
    v3 = true;
  } else {
    v3 = false;
  };
  return std::monostate();
}

}  // namespace modules::conditionals::internal
namespace modules::conditionals::internal {
bool ifLastTerm() {
  if (true) {
    return false;
  } else {
    return true;
  };
}

}  // namespace modules::conditionals::internal
namespace modules::conditionals::internal {
bool ftrue() { return true; }

}  // namespace modules::conditionals::internal
namespace modules::conditionals::internal {
bool conditionalsPolymorphic() {
  if (::modules::conditionals::internal::id<bool>(true)) {
    ::modules::conditionals::internal::id<bool>(true);
  } else {
    ::modules::conditionals::internal::id<bool>(false);
  };
  if (::modules::conditionals::internal::id<bool>(true)) {
    ::modules::conditionals::internal::id<bool>(true);
  } else {
    ::modules::conditionals::internal::id<bool>(false);
  };
  if (::modules::conditionals::internal::fconst<bool, std::monostate>(
          true, std::monostate())) {
    true;
  } else {
    false;
  };
  if (::modules::conditionals::internal::fconst<bool, std::monostate>(
          true, std::monostate())) {
    true;
  } else {
    false;
  };
  if ((::modules::conditionals::internal::id<bool>(true)) ==
      (::modules::conditionals::internal::id<bool>(false))) {
    return (::modules::conditionals::internal::id<bool>(true)) ==
           (::modules::conditionals::internal::id<bool>(false));
  } else {
    return (::modules::conditionals::internal::id<bool>(false)) ==
           (::modules::conditionals::internal::id<bool>(true));
  };
}

}  // namespace modules::conditionals::internal
