#pragma once
#include <string>
#include <vector>
#include <tuple>
#include <cstdio>
#include <sys/wait.h>
#include "bapel/collections.h"
#include "bapel/region.h"

namespace modules::bapel_os {

// @bpl: pub exec: forall ['r: Region, 'c: Region, 'a: Region] (RegionHandle 'r, String 'c, Ptr (Vec 'a (String 'a))) -> (i64, String 'r)
template <typename Reg>
inline std::tuple<int64_t, ::String> exec(Reg* reg, std::string_view cmd_sv, ::Vec<::String>* args) {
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

} // namespace modules::bapel_os

// Temporary 1-cycle bootstrap bridge for print_ffi_decls (removed at end of Phase 0).
using ::modules::bapel_os::exec;
