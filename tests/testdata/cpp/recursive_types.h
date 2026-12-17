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
template <typename a>
struct Tree;
}
namespace modules::recursive_types {
struct IntList;
}
namespace modules::recursive_types {
struct Node;
}
#ifndef BAPEL_ANONYMOUS_3018189094238766321
#define BAPEL_ANONYMOUS_3018189094238766321
namespace anonymous {
struct __anonym_3018189094238766321 {
  const ::modules::recursive_types::Expr* fun;
  const ::modules::recursive_types::Expr* arg;
};
}  // namespace anonymous
#endif
namespace modules::recursive_types {
BAPEL_VARIANT(Expr, (lit, (int64_t)),
              (app, (::anonymous::__anonym_3018189094238766321)));
}
namespace modules::recursive_types {
template <typename a>
BAPEL_VARIANT(Tree, (leaf, (a)),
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
template <typename a>
::modules::recursive_types::Tree<a> mkLeaf(a x);
}
namespace modules::recursive_types {
::modules::recursive_types::Expr mkApp(
    const ::modules::recursive_types::Expr* f,
    const ::modules::recursive_types::Expr* a);
}
namespace modules::recursive_types {
template <typename a>
::modules::recursive_types::Tree<a> mkLeaf(a x) {
  return ::modules::recursive_types::Tree<a>(std::in_place_index<0>, x);
}

}  // namespace modules::recursive_types
namespace modules::recursive_types::inherents {
struct IntList {
  IntList() = delete;
  static inline ::modules::recursive_types::IntList nil() {
    return ::modules::recursive_types::IntList(std::in_place_index<0>,
                                               std::monostate());
  }

  static inline ::modules::recursive_types::IntList cons(
      int64_t v0, const ::modules::recursive_types::IntList* v1) {
    return ::modules::recursive_types::IntList(std::in_place_index<1>,
                                               std::make_tuple(v0, v1));
  }
};
}  // namespace modules::recursive_types::inherents
namespace modules::recursive_types::inherents {
template <typename a>
struct Tree {
  Tree() = delete;
  static inline ::modules::recursive_types::Tree<a> leaf(a val) {
    return ::modules::recursive_types::Tree<a>(std::in_place_index<0>, val);
  }

  static inline ::modules::recursive_types::Tree<a> branch(
      const ::modules::recursive_types::Tree<a>* v0,
      const ::modules::recursive_types::Tree<a>* v1) {
    return ::modules::recursive_types::Tree<a>(std::in_place_index<1>,
                                               std::make_tuple(v0, v1));
  }
};
}  // namespace modules::recursive_types::inherents
namespace modules::recursive_types::inherents {
struct Expr {
  Expr() = delete;
  static inline ::modules::recursive_types::Expr lit(int64_t val) {
    return ::modules::recursive_types::Expr(std::in_place_index<0>, val);
  }
};
}  // namespace modules::recursive_types::inherents
namespace modules::recursive_types::inherents {}
namespace inherents {
using namespace ::modules::recursive_types::inherents;
}
