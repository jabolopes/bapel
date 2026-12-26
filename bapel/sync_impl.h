#pragma once

#include <functional>
#include <mutex>
#include <utility>

#include "bapel/region.h"

namespace modules::bapel_sync {

template <typename A>
struct MutexState {
  std::mutex mu;
  A val;

  explicit MutexState(A v) : val(std::move(v)) {}
};

template <typename A>
struct Mutex {
  MutexState<A>* state = nullptr;
};

template <typename A>
inline Mutex<A> mutex_mk(bapel::Region* reg, A val) {
  auto* st = reg->try_alloc<MutexState<A>>(std::move(val));
  if (st) reg->own(st);
  return Mutex<A>{st};
}

namespace inherents {
template <typename A, typename R>
struct Mutex {
  Mutex() = delete;

  static inline R lock(::modules::bapel_sync::Mutex<A> self,
                       std::function<R(A*)> f) {
    std::lock_guard<std::mutex> guard(self.state->mu);
    return f(&self.state->val);
  }
};
}  // namespace inherents

}  // namespace modules::bapel_sync
