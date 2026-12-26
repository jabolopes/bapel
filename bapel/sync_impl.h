#pragma once

#include <functional>
#include <memory>
#include <mutex>
#include <utility>

namespace modules::bapel_sync {

template <typename A>
struct MutexState {
  std::mutex mu;
  A val;

  explicit MutexState(A v) : val(std::move(v)) {}
};

template <typename A>
struct Mutex {
  std::shared_ptr<MutexState<A>> state;
};

namespace inherents {
template <typename A>
struct Mutex {
  Mutex() = delete;

  static inline ::modules::bapel_sync::Mutex<A> mk(A val) {
    return ::modules::bapel_sync::Mutex<A>{
        std::make_shared<::modules::bapel_sync::MutexState<A>>(std::move(val))};
  }

  template <typename R>
  static inline R lock(::modules::bapel_sync::Mutex<A> self,
                       std::function<R(A*)> f) {
    std::lock_guard<std::mutex> guard(self.state->mu);
    return f(&self.state->val);
  }
};
}  // namespace inherents

}  // namespace modules::bapel_sync
