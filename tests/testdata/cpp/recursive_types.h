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
#include "bapel/stl.h"

struct Expr;
template <typename a>
struct Tree;
struct IntList;
struct Node;
#ifndef __anonym_9642821253775059453_DEFINED
#define __anonym_9642821253775059453_DEFINED
struct __anonym_9642821253775059453 {
  ::SharedPtr<::Expr> fun;
  ::SharedPtr<::Expr> arg;
};
#endif
BAPEL_VARIANT(Expr, (lit, (int64_t)), (app, (__anonym_9642821253775059453)));
template <typename a>
BAPEL_VARIANT(Tree, (leaf, (a)),
              (branch,
               (std::tuple<::SharedPtr<::Tree<a>>, ::SharedPtr<::Tree<a>>>)));
BAPEL_VARIANT(IntList, (nil, (std::monostate)),
              (cons, (std::tuple<int64_t, ::SharedPtr<::IntList>>)));
struct Node {
  int64_t val;
  ::SharedPtr<::Node> next;
};
::Node mkNode(int64_t v);
int64_t sumList(::Ptr<::IntList> l);
template <typename a>
::Tree<a> mkLeaf(a x);
::Expr mkApp(::SharedPtr<::Expr> f, ::SharedPtr<::Expr> a);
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

  static inline ::IntList cons(int64_t v0, ::SharedPtr<::IntList> v1) {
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

  static inline ::Tree<a> branch(::SharedPtr<::Tree<a>> v0,
                                 ::SharedPtr<::Tree<a>> v1) {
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