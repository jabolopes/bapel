
#include "operators.h"

#include "bapel/core.h"

namespace modules::operators::internal {
bool operators() {
  int8_t x = static_cast<int8_t>(0);
  bool y = true;
  (y) || (y);
  (y) && (y);
  neq_op<int8_t>(::modules::bapel_core::inherents::Ptr<int8_t>::mk(x),
                 ::modules::bapel_core::inherents::Ptr<int8_t>::mk(x));
  eq_op<int8_t>(::modules::bapel_core::inherents::Ptr<int8_t>::mk(x),
                ::modules::bapel_core::inherents::Ptr<int8_t>::mk(x));
  gt_op<int8_t>(::modules::bapel_core::inherents::Ptr<int8_t>::mk(x),
                ::modules::bapel_core::inherents::Ptr<int8_t>::mk(x));
  ge_op<int8_t>(::modules::bapel_core::inherents::Ptr<int8_t>::mk(x),
                ::modules::bapel_core::inherents::Ptr<int8_t>::mk(x));
  lt_op<int8_t>(::modules::bapel_core::inherents::Ptr<int8_t>::mk(x),
                ::modules::bapel_core::inherents::Ptr<int8_t>::mk(x));
  le_op<int8_t>(::modules::bapel_core::inherents::Ptr<int8_t>::mk(x),
                ::modules::bapel_core::inherents::Ptr<int8_t>::mk(x));
  ::modules::bapel_core::traits::Numeric<int8_t>::add(x,
                                                      static_cast<int8_t>(1));
  ::modules::bapel_core::traits::Numeric<int8_t>::sub(x,
                                                      static_cast<int8_t>(1));
  ::modules::bapel_core::traits::Numeric<int8_t>::mul(x,
                                                      static_cast<int8_t>(1));
  ::modules::bapel_core::traits::Numeric<int8_t>::div(x,
                                                      static_cast<int8_t>(1));
  !(y);
  ::modules::bapel_core::traits::Numeric<int8_t>::sub(static_cast<int8_t>(0),
                                                      x);
  neq_op<int8_t>(
      ::modules::bapel_core::inherents::Ptr<int8_t>::mk(static_cast<int8_t>(1)),
      ::modules::bapel_core::inherents::Ptr<int8_t>::mk(
          static_cast<int8_t>(2)));
  eq_op<int8_t>(
      ::modules::bapel_core::inherents::Ptr<int8_t>::mk(static_cast<int8_t>(1)),
      ::modules::bapel_core::inherents::Ptr<int8_t>::mk(
          static_cast<int8_t>(2)));
  gt_op<int8_t>(
      ::modules::bapel_core::inherents::Ptr<int8_t>::mk(static_cast<int8_t>(1)),
      ::modules::bapel_core::inherents::Ptr<int8_t>::mk(
          static_cast<int8_t>(2)));
  ge_op<int8_t>(
      ::modules::bapel_core::inherents::Ptr<int8_t>::mk(static_cast<int8_t>(1)),
      ::modules::bapel_core::inherents::Ptr<int8_t>::mk(
          static_cast<int8_t>(2)));
  lt_op<int8_t>(
      ::modules::bapel_core::inherents::Ptr<int8_t>::mk(static_cast<int8_t>(1)),
      ::modules::bapel_core::inherents::Ptr<int8_t>::mk(
          static_cast<int8_t>(2)));
  le_op<int8_t>(
      ::modules::bapel_core::inherents::Ptr<int8_t>::mk(static_cast<int8_t>(1)),
      ::modules::bapel_core::inherents::Ptr<int8_t>::mk(
          static_cast<int8_t>(2)));
  ::modules::bapel_core::traits::Numeric<int8_t>::add(static_cast<int8_t>(1),
                                                      static_cast<int8_t>(2));
  ::modules::bapel_core::traits::Numeric<int8_t>::sub(static_cast<int8_t>(1),
                                                      static_cast<int8_t>(2));
  ::modules::bapel_core::traits::Numeric<int8_t>::mul(static_cast<int8_t>(1),
                                                      static_cast<int8_t>(2));
  ::modules::bapel_core::traits::Numeric<int8_t>::div(static_cast<int8_t>(1),
                                                      static_cast<int8_t>(2));
  ::modules::bapel_core::traits::Numeric<int8_t>::sub(static_cast<int8_t>(0),
                                                      static_cast<int8_t>(1));
  (true) || (false);
  (true) && (false);
  !((y) && (y));
  !((y) || (y));
  !(eq_op<int8_t>(::modules::bapel_core::inherents::Ptr<int8_t>::mk(x),
                  ::modules::bapel_core::inherents::Ptr<int8_t>::mk(
                      static_cast<int8_t>(1))));
  ::modules::bapel_core::traits::Numeric<int8_t>::sub(
      static_cast<int8_t>(0),
      ::modules::bapel_core::traits::Numeric<int8_t>::add(
          x, static_cast<int8_t>(1)));
  !(!(y));
  return !(true);
}

}  // namespace modules::operators::internal
