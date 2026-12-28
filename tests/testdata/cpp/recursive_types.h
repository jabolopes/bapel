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
#include "bapel/region.h"

namespace modules::recursive_types {
struct Expr;
}
namespace modules::recursive_types {
template <typename __bpl_T_a>
struct Tree;
}
namespace modules::recursive_types {
struct IntList;
}
namespace modules::recursive_types {
struct Node;
}
namespace modules::recursive_types {
template <typename __bpl_T_$self>
struct Expr_app {
  const __bpl_T_$self* fun;
  const __bpl_T_$self* arg;
};
}  // namespace modules::recursive_types
namespace modules::recursive_types {
BAPEL_VARIANT(
    Expr, (lit, (int64_t)),
    (app,
     (::modules::recursive_types::Expr_app<::modules::recursive_types::Expr>)));
}
namespace modules::recursive_types {
template <typename __bpl_T_a>
BAPEL_VARIANT(Tree, (leaf, (__bpl_T_a)),
              (branch,
               (std::tuple<const ::modules::recursive_types::Tree<a>*,
                           const ::modules::recursive_types::Tree<a>*>)));
}
namespace modules::recursive_types {
BAPEL_VARIANT(
    IntList, (nil, (std::monostate)),
    (cons, (std::tuple<int64_t, const ::modules::recursive_types::IntList*>)));
}
namespace modules::recursive_types {
struct Node {
  int64_t val;
  const ::modules::recursive_types::Node* next;
};
}  // namespace modules::recursive_types
namespace modules::recursive_types {
::modules::recursive_types::Node mkNode(int64_t v);
}
namespace modules::recursive_types {
int64_t sumList(const ::modules::recursive_types::IntList* l);
}
namespace modules::recursive_types {
template <typename __bpl_T_a>
::modules::recursive_types::Tree<__bpl_T_a> mkLeaf(__bpl_T_a x);
}
namespace modules::recursive_types {
::modules::recursive_types::Expr mkApp(
    const ::modules::recursive_types::Expr* f,
    const ::modules::recursive_types::Expr* a);
}
namespace modules::recursive_types::inherents {
struct IntList {
  IntList() = delete;
  static ::modules::recursive_types::IntList nil();
  static ::modules::recursive_types::IntList cons(
      int64_t v0, const ::modules::recursive_types::IntList* v1);
};
}  // namespace modules::recursive_types::inherents
namespace modules::recursive_types::inherents {
template <typename __bpl_T_a>
struct Tree {
  Tree() = delete;
  static ::modules::recursive_types::Tree<__bpl_T_a> leaf(__bpl_T_a val);
  static ::modules::recursive_types::Tree<__bpl_T_a> branch(
      const ::modules::recursive_types::Tree<__bpl_T_a>* v0,
      const ::modules::recursive_types::Tree<__bpl_T_a>* v1);
};
}  // namespace modules::recursive_types::inherents
namespace modules::recursive_types::inherents {
struct Expr {
  Expr() = delete;
  static ::modules::recursive_types::Expr lit(int64_t val);
  static ::modules::recursive_types::Expr app(
      ::modules::recursive_types::Expr_app<::modules::recursive_types::Expr>
          val);
};
}  // namespace modules::recursive_types::inherents
namespace modules::recursive_types {
template <typename __bpl_T_a>
::modules::recursive_types::Tree<__bpl_T_a> mkLeaf(__bpl_T_a x) {
  return ::modules::recursive_types::Tree<__bpl_T_a>(std::in_place_index<0>, x);
}

}  // namespace modules::recursive_types
namespace modules::recursive_types::inherents {
template <typename __bpl_T_a>
inline ::modules::recursive_types::Tree<__bpl_T_a> Tree<__bpl_T_a>::leaf(
    __bpl_T_a val) {
  return ::modules::recursive_types::Tree<__bpl_T_a>(std::in_place_index<0>,
                                                     val);
}

template <typename __bpl_T_a>
inline ::modules::recursive_types::Tree<__bpl_T_a> Tree<__bpl_T_a>::branch(
    const ::modules::recursive_types::Tree<__bpl_T_a>* v0,
    const ::modules::recursive_types::Tree<__bpl_T_a>* v1) {
  return ::modules::recursive_types::Tree<__bpl_T_a>(std::in_place_index<1>,
                                                     std::make_tuple(v0, v1));
}

}  // namespace modules::recursive_types::inherents