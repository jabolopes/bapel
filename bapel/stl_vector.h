#pragma once
#include <algorithm>
#include <vector>
#include <cstdint>
#include <utility>
#include <variant>

namespace stl {
template <typename T>
using vector = std::vector<T>;
}

// @bpl: pub VectorImpl::mk: forall ['a] () -> stl::vector 'a
// @bpl: pub VectorImpl::push_back: forall ['a] (&stl::vector 'a, 'a) -> ()
// @bpl: pub VectorImpl::pop_back: forall ['a] &stl::vector 'a -> ()
// @bpl: pub VectorImpl::size: forall ['a] &stl::vector 'a -> i64
// @bpl: pub VectorImpl::get: forall ['a] (&stl::vector 'a, i64) -> 'a
// @bpl: pub VectorImpl::get_ptr: forall ['a] (&stl::vector 'a, i64) -> &'a
// @bpl: pub VectorImpl::set: forall ['a] (&stl::vector 'a, i64, 'a) -> ()
// @bpl: pub VectorImpl::sort: forall ['a] &stl::vector 'a -> ()
// @bpl: pub VectorImpl::dedup: forall ['a] &stl::vector 'a -> ()
struct VectorImpl {
  VectorImpl() = delete;

  template <typename T>
  static inline stl::vector<T> mk() {
    return stl::vector<T>();
  }

  template <typename T>
  static inline std::monostate push_back(stl::vector<T>* v, T value) {
    v->push_back(std::move(value));
    return std::monostate();
  }

  template <typename T>
  static inline std::monostate pop_back(stl::vector<T>* v) {
    if (!v->empty()) v->pop_back();
    return std::monostate();
  }

  template <typename T>
  static inline int64_t size(stl::vector<T>* v) {
    return v->size();
  }

  template <typename T>
  static inline T get(stl::vector<T>* v, int64_t index) {
    return (*v)[index];
  }

  template <typename T>
  static inline T* get_ptr(stl::vector<T>* v, int64_t index) {
    return &(*v)[index];
  }

  template <typename T>
  static inline std::monostate set(stl::vector<T>* v, int64_t index, T value) {
    (*v)[index] = std::move(value);
    return std::monostate();
  }

  template <typename T>
  static inline std::monostate sort(stl::vector<T>* v) {
    std::sort(v->begin(), v->end());
    return std::monostate();
  }

  template <typename T>
  static inline std::monostate dedup(stl::vector<T>* v) {
    v->erase(std::unique(v->begin(), v->end()), v->end());
    return std::monostate();
  }
};


