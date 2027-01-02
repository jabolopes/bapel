#pragma once

#include <array>
#include <cmath>
#include <cstdlib>
#include <functional>
#include <optional>
#include <string>
#include <tuple>
#include <variant>
#include <vector>

#include "bapel/core.h"
#include "bapel/core_variant.h"

namespace modules::number_literals::internal {
std::monostate callWithIDs();
}
namespace modules::number_literals::internal {
std::monostate callWithIDAndLiterals();
}
namespace modules::number_literals::internal {
std::monostate callWithLiterals();
}
namespace modules::number_literals::internal {
std::monostate letWithIDs();
}
namespace modules::number_literals::internal {
std::monostate letWithIDAndLiterals();
}
namespace modules::number_literals::internal {
std::monostate letWithLiterals();
}
namespace modules::number_literals::internal {
std::monostate assignWithIDs();
}
namespace modules::number_literals::internal {
std::monostate assignWithIDAndLiterals();
}
namespace modules::number_literals::internal {
std::monostate assignWithLiterals();
}
namespace modules::number_literals::internal {
int8_t returnWithIDs();
}
namespace modules::number_literals::internal {
int8_t returnWithIDAndLiterals();
}
namespace modules::number_literals::internal {
int8_t returnWithLiterals();
}
