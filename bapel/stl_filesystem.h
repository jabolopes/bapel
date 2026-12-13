#pragma once

#include <filesystem>
#include <fstream>
#include <sstream>
#include <string>
#include "bapel/stl_optional.h"

// @bpl: pub fs::exists: stl::string -> bool
// @bpl: pub fs::create_directories: stl::string -> bool
// @bpl: pub fs::remove: stl::string -> bool
// @bpl: pub fs::copy: (stl::string, stl::string) -> bool
// @bpl: pub fs::current_path: () -> stl::string
// @bpl: pub fs::set_current_path: stl::string -> bool
// @bpl: pub fs::extension: stl::string -> stl::string
// @bpl: pub fs::parent_path: stl::string -> stl::string
// @bpl: pub fs::stem: stl::string -> stl::string
namespace fs {

inline bool exists(const std::string& path) {
    return std::filesystem::exists(path);
}

inline bool create_directories(const std::string& path) {
    try {
        std::filesystem::create_directories(path);
        return true;
    } catch (...) {
        return false;
    }
}

inline bool remove(const std::string& path) {
    try {
        return std::filesystem::remove(path);
    } catch (...) {
        return false;
    }
}

inline bool copy(const std::string& src, const std::string& dst) {
    try {
        std::filesystem::copy(src, dst, std::filesystem::copy_options::overwrite_existing);
        return true;
    } catch (...) {
        return false;
    }
}

inline std::string current_path() {
    return std::filesystem::current_path().string();
}

inline bool set_current_path(const std::string& path) {
    try {
        std::filesystem::current_path(path);
        return true;
    } catch (...) {
        return false;
    }
}

inline std::string extension(const std::string& path) {
    return std::filesystem::path(path).extension().string();
}

inline std::string parent_path(const std::string& path) {
    return std::filesystem::path(path).parent_path().string();
}

inline std::string stem(const std::string& path) {
    return std::filesystem::path(path).stem().string();
}

// @bpl: pub fs::join: (stl::string, stl::string) -> stl::string
inline std::string join(const std::string& a, const std::string& b) {
    return (std::filesystem::path(a) / b).string();
}

// TODO: read_file, write_file, and lexically_normal are convenience helpers
// rather than direct STL equivalents; eventually remove or move them out of
// stl_filesystem.h.
// @bpl: pub fs::lexically_normal: forall ['r: Region, 'p: Region] (RegionHandle 'r, String 'p) -> String 'r
template <typename Reg>
inline ::String lexically_normal(Reg* reg, std::string_view path) {
    std::string norm = std::filesystem::path(path).lexically_normal().string();
    return reg->copy_string(norm);
}

// @bpl: pub fs::read_file: forall ['r: Region, 'p: Region] (RegionHandle 'r, String 'p) -> Optional (String 'r)
template <typename Reg>
inline Optional<::String> read_file(Reg* reg, std::string_view path) {
    std::ifstream file(std::string(path).c_str());
    if (!file.is_open()) {
        return std::nullopt;
    }
    std::ostringstream buffer;
    buffer << file.rdbuf();
    std::string content = buffer.str();
    return std::make_optional(reg->copy_string(content));
}

// @bpl: pub fs::write_file: forall ['r: Region] (&stl::string, String 'r) -> bool
inline bool write_file(const std::string* path, std::string_view content) {
    std::ofstream file(*path);
    if (!file.is_open()) {
        return false;
    }
    file << content;
    return file.good();
}

} // namespace fs

