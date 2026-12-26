#pragma once
#include <atomic>
#include <string>
#include <vector>
#include <tuple>
#include <chrono>
#include <cstdio>
#include <sys/wait.h>
#include "bapel/collections.h"
#include "bapel/region.h"

namespace modules::bapel_os {

template <typename Reg>
inline std::tuple<int64_t, ::modules::bapel_core::String> exec(Reg* reg, std::string_view cmd_sv, ::modules::bapel_collections::Vec<::modules::bapel_core::String>* args) {
    std::string cmd(cmd_sv);
    int64_t n = args->size();
    for (int64_t i = 0; i < n; ++i) {
        cmd += " \"";
        cmd += args->at(i).view();
        cmd += "\"";
    }
    cmd += " 2>&1";

    std::string result;
    char buffer[128];
    FILE* pipe = popen(cmd.c_str(), "r");
    if (!pipe) {
        return { -1, reg->copy_string("popen failed") };
    }
    while (fgets(buffer, sizeof(buffer), pipe) != NULL) {
        result += buffer;
    }
    int status = pclose(pipe);
    int exit_code = WEXITSTATUS(status);
    return { exit_code, reg->copy_string(result) };
}

inline int64_t monotonic_now_ns() {
    auto now = std::chrono::steady_clock::now().time_since_epoch();
    return std::chrono::duration_cast<std::chrono::nanoseconds>(now).count();
}

inline std::atomic<int64_t>& infer_ns_counter() {
    static std::atomic<int64_t> total{0};
    return total;
}

inline std::atomic<int64_t>& typecheck_ns_counter() {
    static std::atomic<int64_t> total{0};
    return total;
}

inline std::monostate add_infer_ns(int64_t ns) {
    infer_ns_counter().fetch_add(ns, std::memory_order_relaxed);
    return std::monostate();
}

inline std::monostate add_typecheck_ns(int64_t ns) {
    typecheck_ns_counter().fetch_add(ns, std::memory_order_relaxed);
    return std::monostate();
}

inline int64_t infer_total_ns() { return infer_ns_counter().load(std::memory_order_relaxed); }

inline int64_t typecheck_total_ns() { return typecheck_ns_counter().load(std::memory_order_relaxed); }

} // namespace modules::bapel_os

