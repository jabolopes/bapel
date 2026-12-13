#pragma once

#include <cstdint>
#include <string>
#include <string_view>
#include "bapel/stl_string.h"

// @bpl: pub fnv1a_hash_str: forall ['r: Region] String 'r -> stl::string
inline stl::string fnv1a_hash_str(std::string_view s) {
  uint64_t h = 14695981039346656037ULL;
  for (unsigned char c : s) {
    h ^= c;
    h *= 1099511628211ULL;
  }
  return std::to_string(h);
}
