#pragma once
#include <vector>
#include <string>
#include <variant>
#include "bapel/collections.h"
#include "bapel/region.h"

namespace modules::bapel_args {

using Argc = int;
using Argv = char**;

namespace internal {
inline std::vector<std::string> main_args;
} // namespace internal

inline std::monostate init(Argc argc, Argv argv) {
    internal::main_args.clear();
    for (int i = 0; i < argc; ++i) {
        internal::main_args.push_back(argv[i]);
    }
    return std::monostate();
}

template <typename Reg>
inline ::modules::bapel_collections::Vec<::modules::bapel_core::String> get_args(Reg* reg) {
    ::modules::bapel_collections::Vec<::modules::bapel_core::String> out(reg);
    for (const auto& s : internal::main_args) {
        out.push(reg->copy_string(s));
    }
    return out;
}

} // namespace modules::bapel_args

