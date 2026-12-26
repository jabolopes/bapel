#pragma once

#include <atomic>
#include <condition_variable>
#include <cstdint>
#include <deque>
#include <functional>
#include <memory>
#include <mutex>
#include <optional>
#include <thread>
#include <utility>
#include <vector>

#include "bapel/collections.h"
#include "bapel/region.h"

namespace modules::bapel_thread {

inline int64_t num_cpus() {
  unsigned int n = std::thread::hardware_concurrency();
  return n > 0 ? static_cast<int64_t>(n) : 1;
}

struct ThreadPoolState {
  std::mutex mu;
  std::condition_variable cv;
  std::deque<std::function<void()>> queue;
  std::vector<std::thread> workers;
  bool stop = false;

  explicit ThreadPoolState(int64_t num_threads) {
    if (num_threads < 1) num_threads = 1;
    workers.reserve(static_cast<size_t>(num_threads));
    for (int64_t i = 0; i < num_threads; ++i) {
      workers.emplace_back([this]() { worker_loop(); });
    }
  }

  ~ThreadPoolState() {
    {
      std::lock_guard<std::mutex> lock(mu);
      stop = true;
    }
    cv.notify_all();
    for (auto& w : workers) {
      if (w.joinable()) w.join();
    }
  }

  void submit(std::function<void()> task) {
    {
      std::lock_guard<std::mutex> lock(mu);
      queue.push_back(std::move(task));
    }
    cv.notify_one();
  }

  void worker_loop() {
    while (true) {
      std::function<void()> task;
      {
        std::unique_lock<std::mutex> lock(mu);
        cv.wait(lock, [this]() { return stop || !queue.empty(); });
        if (stop && queue.empty()) return;
        task = std::move(queue.front());
        queue.pop_front();
      }
      task();
    }
  }
};

struct Scope {
  std::shared_ptr<ThreadPoolState> pool;
  std::mutex mu;
  std::condition_variable cv;
  int64_t in_flight = 0;

  explicit Scope(std::shared_ptr<ThreadPoolState> p) : pool(std::move(p)) {}

  void spawn_raw(std::function<void()> task) {
    {
      std::lock_guard<std::mutex> lock(mu);
      ++in_flight;
    }
    pool->submit([this, fn = std::move(task)]() {
      fn();
      {
        std::lock_guard<std::mutex> lock(mu);
        --in_flight;
        if (in_flight == 0) cv.notify_all();
      }
    });
  }

  void wait() {
    std::unique_lock<std::mutex> lock(mu);
    cv.wait(lock, [this]() { return in_flight == 0; });
  }
};

struct ThreadPool {
  std::shared_ptr<ThreadPoolState> state;
};

namespace inherents {

struct Scope {
  Scope() = delete;

  static inline std::monostate spawn(::modules::bapel_thread::Scope* self,
                                     std::function<void()> f) {
    self->spawn_raw(std::move(f));
    return std::monostate();
  }
};

struct ThreadPool {
  ThreadPool() = delete;

  static inline ::modules::bapel_thread::ThreadPool mk(int64_t num_threads) {
    return ::modules::bapel_thread::ThreadPool{
        std::make_shared<::modules::bapel_thread::ThreadPoolState>(num_threads)};
  }

  static inline ::modules::bapel_thread::ThreadPool global() {
    static auto state = std::make_shared<::modules::bapel_thread::ThreadPoolState>(
        ::modules::bapel_thread::num_cpus());
    return ::modules::bapel_thread::ThreadPool{state};
  }

  static inline std::monostate run_scope(
      ::modules::bapel_thread::ThreadPool* self,
      std::function<void(::modules::bapel_thread::Scope*)> f) {
    ::modules::bapel_thread::Scope sc(self->state);
    f(&sc);
    sc.wait();
    return std::monostate();
  }

  static inline std::monostate parallel_for(
      ::modules::bapel_thread::ThreadPool* self,
      int64_t count,
      std::function<void(int64_t)> f) {
    if (count <= 0) return std::monostate();
    ::modules::bapel_thread::Scope sc(self->state);
    for (int64_t i = 0; i < count; ++i) {
      sc.spawn_raw([f, i]() { f(i); });
    }
    sc.wait();
    return std::monostate();
  }

  template <typename A, typename B>
  static inline ::modules::bapel_collections::Vec<B> parallel_map(
      ::modules::bapel_thread::ThreadPool* self,
      bapel::Region* dst_reg,
      ::modules::bapel_collections::Vec<A>* items,
      std::function<B(bapel::Region*, A*)> f) {
    int64_t n = items->size();
    ::modules::bapel_collections::Vec<B> results(dst_reg);
    if (n <= 0) return results;

    std::vector<std::optional<B>> slots(static_cast<size_t>(n));
    std::mutex merge_mu;

    ::modules::bapel_thread::Scope sc(self->state);
    for (int64_t i = 0; i < n; ++i) {
      A* item_ptr = &items->at(i);
      sc.spawn_raw([f, item_ptr, i, dst_reg, &slots, &merge_mu]() {
        auto task_out = std::make_unique<bapel::ArenaRegion>("parallel_map_task", nullptr);
        B val = f(&task_out->region, item_ptr);
        std::lock_guard<std::mutex> lock(merge_mu);
        dst_reg->merge(std::move(task_out));
        slots[static_cast<size_t>(i)].emplace(std::move(val));
      });
    }
    sc.wait();

    for (int64_t i = 0; i < n; ++i) {
      results.push(std::move(*slots[static_cast<size_t>(i)]));
    }
    return results;
  }
};

}  // namespace inherents

}  // namespace modules::bapel_thread
