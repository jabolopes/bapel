#pragma once
#include <vector>
#include <string>
#include <variant>
#include "bapel/region.h"

// @bpl: pub type args::Argc
// @bpl: pub type args::Argv
namespace args {

using Argc = int;
using Argv = char**;

namespace internal {
inline std::vector<std::string> main_args;
} // namespace internal

// @bpl: pub args::init: (args::Argc, args::Argv) -> ()
inline std::monostate init(Argc argc, Argv argv) {
    internal::main_args.clear();
    for (int i = 0; i < argc; ++i) {
        internal::main_args.push_back(argv[i]);
    }
    return std::monostate();
}

// @bpl: pub args::get_args: forall ['r: Region] RegionHandle 'r -> Vec 'r (String 'r)
template <typename Reg>
inline ::Vec<::String> get_args(Reg* reg) {
    ::Vec<::String> out(reg);
    for (const auto& s : internal::main_args) {
        out.push(reg->copy_string(s));
    }
    return out;
}

} // namespace args
