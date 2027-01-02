
#include "number_literals.h"

#include "bapel/core.h"

namespace modules::number_literals::internal {
std::monostate callWithIDs() {
  int8_t i = static_cast<int8_t>(0);
  int8_t j = static_cast<int8_t>(0);
  ::modules::bapel_core::traits::Numeric<int8_t>::add(i, j);
  return std::monostate();
}

}  // namespace modules::number_literals::internal
namespace modules::number_literals::internal {
std::monostate callWithIDAndLiterals() {
  int8_t i = static_cast<int8_t>(0);
  ::modules::bapel_core::traits::Numeric<int8_t>::add(i,
                                                      static_cast<int8_t>(1));
  return std::monostate();
}

}  // namespace modules::number_literals::internal
namespace modules::number_literals::internal {
std::monostate callWithLiterals() {
  int8_t i = static_cast<int8_t>(0);
  ::modules::bapel_core::traits::Numeric<int8_t>::add(i,
                                                      static_cast<int8_t>(1));
  return std::monostate();
}

}  // namespace modules::number_literals::internal
namespace modules::number_literals::internal {
std::monostate letWithIDs() {
  int8_t i = static_cast<int8_t>(0);
  int8_t j = static_cast<int8_t>(0);
  int8_t x = ::modules::bapel_core::traits::Numeric<int8_t>::add(i, j);
  return std::monostate();
}

}  // namespace modules::number_literals::internal
namespace modules::number_literals::internal {
std::monostate letWithIDAndLiterals() {
  int8_t i = static_cast<int8_t>(0);
  int8_t x = ::modules::bapel_core::traits::Numeric<int8_t>::add(
      i, static_cast<int8_t>(1));
  return std::monostate();
}

}  // namespace modules::number_literals::internal
namespace modules::number_literals::internal {
std::monostate letWithLiterals() {
  int8_t x = ::modules::bapel_core::traits::Numeric<int8_t>::add(
      static_cast<int8_t>(1), static_cast<int8_t>(2));
  return std::monostate();
}

}  // namespace modules::number_literals::internal
namespace modules::number_literals::internal {
std::monostate assignWithIDs() {
  int8_t x = static_cast<int8_t>(0);
  int8_t i = static_cast<int8_t>(0);
  int8_t j = static_cast<int8_t>(0);
  x = ::modules::bapel_core::traits::Numeric<int8_t>::add(i, j);
  return std::monostate();
}

}  // namespace modules::number_literals::internal
namespace modules::number_literals::internal {
std::monostate assignWithIDAndLiterals() {
  int8_t x = static_cast<int8_t>(0);
  int8_t i = static_cast<int8_t>(0);
  x = ::modules::bapel_core::traits::Numeric<int8_t>::add(
      i, static_cast<int8_t>(1));
  return std::monostate();
}

}  // namespace modules::number_literals::internal
namespace modules::number_literals::internal {
std::monostate assignWithLiterals() {
  int8_t x = static_cast<int8_t>(0);
  x = ::modules::bapel_core::traits::Numeric<int8_t>::add(
      static_cast<int8_t>(1), static_cast<int8_t>(2));
  return std::monostate();
}

}  // namespace modules::number_literals::internal
namespace modules::number_literals::internal {
int8_t returnWithIDs() {
  int8_t i = static_cast<int8_t>(0);
  int8_t j = static_cast<int8_t>(0);
  return ::modules::bapel_core::traits::Numeric<int8_t>::add(i, j);
}

}  // namespace modules::number_literals::internal
namespace modules::number_literals::internal {
int8_t returnWithIDAndLiterals() {
  int8_t i = static_cast<int8_t>(0);
  return ::modules::bapel_core::traits::Numeric<int8_t>::add(
      i, static_cast<int8_t>(1));
}

}  // namespace modules::number_literals::internal
namespace modules::number_literals::internal {
int8_t returnWithLiterals() {
  return ::modules::bapel_core::traits::Numeric<int8_t>::add(
      static_cast<int8_t>(1), static_cast<int8_t>(2));
}

}  // namespace modules::number_literals::internal
