
#include "operators.h"

#include "bapel/core.h"

namespace modules::operators::internal {
bool operators() {
  int8_t x = static_cast<int8_t>(0);
  bool y = true;
  (y) || (y);
  (y) && (y);
  (x) != (x);
  (x) == (x);
  (x) > (x);
  (x) >= (x);
  (x) < (x);
  (x) <= (x);
  (x) + (static_cast<int8_t>(1));
  (x) - (static_cast<int8_t>(1));
  (x) * (static_cast<int8_t>(1));
  (x) / (static_cast<int8_t>(1));
  !(y);
  (static_cast<int8_t>(0)) - (x);
  (static_cast<int8_t>(1)) != (static_cast<int8_t>(2));
  (static_cast<int8_t>(1)) == (static_cast<int8_t>(2));
  (static_cast<int8_t>(1)) > (static_cast<int8_t>(2));
  (static_cast<int8_t>(1)) >= (static_cast<int8_t>(2));
  (static_cast<int8_t>(1)) < (static_cast<int8_t>(2));
  (static_cast<int8_t>(1)) <= (static_cast<int8_t>(2));
  (static_cast<int8_t>(1)) + (static_cast<int8_t>(2));
  (static_cast<int8_t>(1)) - (static_cast<int8_t>(2));
  (static_cast<int8_t>(1)) * (static_cast<int8_t>(2));
  (static_cast<int8_t>(1)) / (static_cast<int8_t>(2));
  (static_cast<int8_t>(0)) - (static_cast<int8_t>(1));
  (true) || (false);
  (true) && (false);
  !((y) && (y));
  !((y) || (y));
  !((x) == (static_cast<int8_t>(1)));
  (static_cast<int8_t>(0)) - ((x) + (static_cast<int8_t>(1)));
  !(!(y));
  return !(true);
}

}  // namespace modules::operators::internal
