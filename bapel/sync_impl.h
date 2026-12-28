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

namespace inherents {
template <typename A>
struct Mutex {
  Mutex() = delete;

  static inline ::modules::bapel_sync::Mutex<A> mk(bapel::Region* reg, A val) {
    auto* st = reg->try_alloc<::modules::bapel_sync::MutexState<A>>(std::move(val));
    if (st) reg->own(st);
    return ::modules::bapel_sync::Mutex<A>{st};
  }

  template <typename R>
  static inline R lock(::modules::bapel_sync::Mutex<A> self,
                       std::function<R(A*)> f) {
    std::lock_guard<std::mutex> guard(self.state->mu);
    return f(&self.state->val);
  }
};
}  // namespace inherents

template <typename T>
struct SyncRegionState {
  std::mutex mu;
  bapel::ArenaRegion arena;
  T val;

  explicit SyncRegionState(bapel::Region* parent_reg, std::function<T(bapel::Region*)> init)
      : arena("sync_region", parent_reg), val(init(&arena.region)) {}
};

template <typename T>
struct SyncRegion {
  SyncRegionState<T>* state = nullptr;
};

namespace inherents {
template <typename T>
struct SyncRegion {
  SyncRegion() = delete;

  static inline ::modules::bapel_sync::SyncRegion<T> mk(
      bapel::Region* parent_reg, std::function<T(bapel::Region*)> init) {
    auto* st = parent_reg->try_alloc<::modules::bapel_sync::SyncRegionState<T>>(
        parent_reg, std::move(init));
    if (st) parent_reg->own(st);
    return ::modules::bapel_sync::SyncRegion<T>{st};
  }

  template <typename R>
  static inline R lock(::modules::bapel_sync::SyncRegion<T> self,
                       std::function<R(bapel::Region*, T*)> f) {
    std::lock_guard<std::mutex> guard(self.state->mu);
    return f(&self.state->arena.region, &self.state->val);
  }
};
}  // namespace inherents

}  // namespace modules::bapel_sync
