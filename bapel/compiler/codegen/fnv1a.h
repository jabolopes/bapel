#pragma once

#include <cstdint>
#include <string>
#include <string_view>
#include "bapel/core_region.h"

namespace modules::bapel_compiler_codegen_cpp {

// @bpl: pub fnv1a_hash_str: forall ['r: Region, 's: Region] (RegionHandle 'r, String 's) -> String 'r
inline ::String fnv1a_hash_str(bapel::Region* reg, std::string_view s) {
  uint64_t h = 14695981039346656037ULL;
  for (unsigned char c : s) {
    h ^= c;
    h *= 1099511628211ULL;
  }
  std::string str = std::to_string(h);
  return inherents::String::from_view(reg, str);
}

} // namespace modules::bapel_compiler_codegen_cpp

// Temporary 1-cycle bootstrap bridge for print_ffi_decls (removed at end of Phase 0).
using ::modules::bapel_compiler_codegen_cpp::fnv1a_hash_str;
