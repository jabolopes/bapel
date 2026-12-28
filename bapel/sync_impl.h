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

template <typename T>
inline SyncRegion<T> sync_region_mk(bapel::Region* parent_reg,
                                    std::function<T(bapel::Region*)> init) {
  auto* st = parent_reg->try_alloc<SyncRegionState<T>>(parent_reg, std::move(init));
  if (st) parent_reg->own(st);
  return SyncRegion<T>{st};
}

template <typename T, typename R>
inline R sync_region_lock(SyncRegion<T> self,
                          std::function<R(bapel::Region*, T*)> f) {
  std::lock_guard<std::mutex> guard(self.state->mu);
  return f(&self.state->arena.region, &self.state->val);
}

}  // namespace modules::bapel_sync
