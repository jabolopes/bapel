#pragma once

#include "bapel/collections.h"
#include "bapel/core.h"
#include "bapel/region.h"

#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <sstream>
#include <string>
#include <string_view>
#include <tuple>
#include <unistd.h>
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

inline bapel::RegionString clang_format(bapel::Region* reg, std::string_view filename, std::string_view code) {
  std::filesystem::path dir = std::filesystem::temp_directory_path() / ("bapel_cf_" + std::to_string(getpid()));
  std::error_code ec;
  std::filesystem::create_directories(dir, ec);
  std::filesystem::path path = dir / std::filesystem::path{std::string(filename)}.filename();
  {
    std::ofstream ofs(path);
    ofs.write(code.data(), static_cast<std::streamsize>(code.size()));
  }
  std::string cmd = "clang-format -i " + path.string() + " 2>/dev/null";
  (void)std::system(cmd.c_str());
  std::ifstream ifs(path);
  std::ostringstream oss;
  oss << ifs.rdbuf();
  std::filesystem::remove_all(dir, ec);
  return reg->copy_string(oss.str());
}

inline int64_t global_bytes_allocated() {
  return static_cast<int64_t>(bapel::global_region().bytes_allocated());
}

inline std::tuple<int64_t, bapel::RegionString> run_cmd(bapel::Region* reg, std::string_view cmd) {
  std::string full_cmd = std::string(cmd) + " 2>&1";
  FILE* fp = popen(full_cmd.c_str(), "r");
  if (!fp) {
    return {-1, reg->copy_string("failed to execute command")};
  }
  char buf[1024];
  std::string output;
  while (fgets(buf, sizeof(buf), fp) != nullptr) {
    output += buf;
  }
  int ret = pclose(fp);
  return {static_cast<int64_t>(ret), reg->copy_string(output)};
}

inline int64_t count_bpl_loc(std::string_view dir) {
  int64_t total = 0;
  std::error_code ec;
  std::filesystem::path root{std::string(dir)};
  if (std::filesystem::is_regular_file(root, ec)) {
    std::ifstream ifs(root);
    std::string line;
    while (std::getline(ifs, line)) ++total;
    return total;
  }
  if (!std::filesystem::is_directory(root, ec)) return 0;
  for (const auto& entry : std::filesystem::recursive_directory_iterator(root, ec)) {
    if (entry.is_regular_file(ec) && entry.path().extension() == ".bpl") {
      std::ifstream ifs(entry.path());
      std::string line;
      while (std::getline(ifs, line)) ++total;
    }
  }
  return total;
}

}  // namespace modules::tests_test_util
