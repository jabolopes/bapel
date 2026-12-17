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

struct Expr;
template <typename a>
struct Tree;
struct IntList;
struct Node;
#ifndef BAPEL_ANONYMOUS_3018189094238766321
#define BAPEL_ANONYMOUS_3018189094238766321
namespace anonymous {
struct __anonym_3018189094238766321 {
  const ::Expr* fun;
  const ::Expr* arg;
};
}  // namespace anonymous
#endif
BAPEL_VARIANT(Expr, (lit, (int64_t)),
              (app, (::anonymous::__anonym_3018189094238766321)));
template <typename a>
BAPEL_VARIANT(Tree, (leaf, (a)),
              (branch, (std::tuple<const ::Tree<a>*, const ::Tree<a>*>)));
BAPEL_VARIANT(IntList, (nil, (std::monostate)),
              (cons, (std::tuple<int64_t, const ::IntList*>)));
struct Node {
  int64_t val;
  const ::Node* next;
};
::Node mkNode(int64_t v);
int64_t sumList(const ::IntList* l);
template <typename a>
::Tree<a> mkLeaf(a x);
::Expr mkApp(const ::Expr* f, const ::Expr* a);
template <typename a>
::Tree<a> mkLeaf(a x) {
  return ::Tree<a>(std::in_place_index<0>, x);
}

namespace inherents {
struct IntList {
  IntList() = delete;
  static inline ::IntList nil() {
    return ::IntList(std::in_place_index<0>, std::monostate());
  }

  static inline ::IntList cons(int64_t v0, const ::IntList* v1) {
    return ::IntList(std::in_place_index<1>, std::make_tuple(v0, v1));
  }
};
}  // namespace inherents
namespace inherents {
template <typename a>
struct Tree {
  Tree() = delete;
  static inline ::Tree<a> leaf(a val) {
    return ::Tree<a>(std::in_place_index<0>, val);
  }

  static inline ::Tree<a> branch(const ::Tree<a>* v0, const ::Tree<a>* v1) {
    return ::Tree<a>(std::in_place_index<1>, std::make_tuple(v0, v1));
  }
};
}  // namespace inherents
namespace inherents {
struct Expr {
  Expr() = delete;
  static inline ::Expr lit(int64_t val) {
    return ::Expr(std::in_place_index<0>, val);
  }
};
}  // namespace inherents