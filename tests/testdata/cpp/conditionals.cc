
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
  if (eq_op<bool>(::modules::bapel_core::inherents::Ptr<bool>::mk(true),
                  ::modules::bapel_core::inherents::Ptr<bool>::mk(false))) {
    false;
    std::monostate();
  };
  bool v1;
  if (eq_op<bool>(::modules::bapel_core::inherents::Ptr<bool>::mk(true),
                  ::modules::bapel_core::inherents::Ptr<bool>::mk(false))) {
    v1 = false;
  } else {
    v1 = true;
  };
  if (eq_op<bool>(::modules::bapel_core::inherents::Ptr<bool>::mk(true),
                  ::modules::bapel_core::inherents::Ptr<bool>::mk(false))) {
    false;
  } else if (eq_op<bool>(
                 ::modules::bapel_core::inherents::Ptr<bool>::mk(false),
                 ::modules::bapel_core::inherents::Ptr<bool>::mk(true))) {
    true;
  } else {
    false;
  };
  bool v2;
  if (eq_op<bool>(::modules::bapel_core::inherents::Ptr<bool>::mk(true),
                  ::modules::bapel_core::inherents::Ptr<bool>::mk(false))) {
    v2 = false;
  } else if (eq_op<bool>(
                 ::modules::bapel_core::inherents::Ptr<bool>::mk(false),
                 ::modules::bapel_core::inherents::Ptr<bool>::mk(true))) {
    v2 = true;
  } else {
    v2 = false;
  };
  if (eq_op<bool>(::modules::bapel_core::inherents::Ptr<bool>::mk(true),
                  ::modules::bapel_core::inherents::Ptr<bool>::mk(false))) {
    false;
  } else if (eq_op<bool>(
                 ::modules::bapel_core::inherents::Ptr<bool>::mk(false),
                 ::modules::bapel_core::inherents::Ptr<bool>::mk(true))) {
    true;
  } else {
    false;
  };
  bool v3;
  if (eq_op<bool>(::modules::bapel_core::inherents::Ptr<bool>::mk(true),
                  ::modules::bapel_core::inherents::Ptr<bool>::mk(false))) {
    v3 = false;
  } else if (eq_op<bool>(
                 ::modules::bapel_core::inherents::Ptr<bool>::mk(false),
                 ::modules::bapel_core::inherents::Ptr<bool>::mk(true))) {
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
  if (eq_op<bool>(::modules::bapel_core::inherents::Ptr<bool>::mk(
                      ::modules::conditionals::internal::id<bool>(true)),
                  ::modules::bapel_core::inherents::Ptr<bool>::mk(
                      ::modules::conditionals::internal::id<bool>(false)))) {
    return eq_op<bool>(::modules::bapel_core::inherents::Ptr<bool>::mk(
                           ::modules::conditionals::internal::id<bool>(true)),
                       ::modules::bapel_core::inherents::Ptr<bool>::mk(
                           ::modules::conditionals::internal::id<bool>(false)));
  } else {
    return eq_op<bool>(::modules::bapel_core::inherents::Ptr<bool>::mk(
                           ::modules::conditionals::internal::id<bool>(false)),
                       ::modules::bapel_core::inherents::Ptr<bool>::mk(
                           ::modules::conditionals::internal::id<bool>(true)));
  };
}

}  // namespace modules::conditionals::internal
