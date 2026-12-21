#pragma once

#include "bapel/collections.h"
#include "bapel/core.h"
#include "bapel/region.h"

#include <algorithm>
#include <filesystem>
#include <string>
#include <string_view>
#include <vector>

namespace modules::tests_test_util {

inline bool glob_match(std::string_view pat, std::string_view str) {
  size_t p = 0, s = 0;
  size_t star_p = std::string_view::npos, star_s = 0;
  while (s < str.size()) {
    if (p < pat.size() && (pat[p] == '?' || pat[p] == str[s])) {
      ++p;
      ++s;
    } else if (p < pat.size() && pat[p] == '*') {
      star_p = p++;
      star_s = s;
    } else if (star_p != std::string_view::npos) {
      p = star_p + 1;
      s = ++star_s;
    } else {
      return false;
    }
  }
  while (p < pat.size() && pat[p] == '*') ++p;
  return p == pat.size();
}

inline bapel::Vec<bapel::RegionString> glob(bapel::Region* reg, std::string_view pattern) {
  bapel::Vec<bapel::RegionString> out(reg);
  std::filesystem::path pat_path{std::string(pattern)};
  std::filesystem::path dir = pat_path.parent_path();
  std::string file_pat = pat_path.filename().string();
  if (dir.empty()) dir = ".";

  std::vector<std::string> matches;
  std::error_code ec;
  if (std::filesystem::exists(dir, ec) && std::filesystem::is_directory(dir, ec)) {
    for (const auto& entry : std::filesystem::directory_iterator(dir, ec)) {
      if (entry.is_regular_file(ec)) {
        std::string name = entry.path().filename().string();
        if (glob_match(file_pat, name)) {
          matches.push_back(entry.path().string());
        }
      }
    }
  }
  std::sort(matches.begin(), matches.end());
  for (const auto& m : matches) {
    out.push(reg->copy_string(m));
  }
  return out;
}

}  // namespace modules::tests_test_util
