#pragma once

#include <filesystem>
#include <fstream>
#include <sstream>
#include <string>
#include <string_view>

// @bpl: pub fs::exists: forall ['p: Region] String 'p -> bool
// @bpl: pub fs::create_directories: forall ['p: Region] String 'p -> bool
// @bpl: pub fs::remove: forall ['p: Region] String 'p -> bool
// @bpl: pub fs::copy: forall ['a: Region, 'b: Region] (String 'a, String 'b) -> bool
// @bpl: pub fs::current_path: forall ['r: Region] RegionHandle 'r -> String 'r
// @bpl: pub fs::set_current_path: forall ['p: Region] String 'p -> bool
// @bpl: pub fs::extension: forall ['r: Region, 'p: Region] (RegionHandle 'r, String 'p) -> String 'r
// @bpl: pub fs::parent_path: forall ['r: Region, 'p: Region] (RegionHandle 'r, String 'p) -> String 'r
// @bpl: pub fs::stem: forall ['r: Region, 'p: Region] (RegionHandle 'r, String 'p) -> String 'r
namespace fs {

inline bool exists(std::string_view path) {
    return std::filesystem::exists(std::filesystem::path(path));
}

inline bool create_directories(std::string_view path) {
    try {
        std::filesystem::create_directories(std::filesystem::path(path));
        return true;
    } catch (...) {
        return false;
    }
}

inline bool remove(std::string_view path) {
    try {
        return std::filesystem::remove(std::filesystem::path(path));
    } catch (...) {
        return false;
    }
}

inline bool copy(std::string_view src, std::string_view dst) {
    try {
        std::filesystem::copy(std::filesystem::path(src), std::filesystem::path(dst),
                              std::filesystem::copy_options::overwrite_existing);
        return true;
    } catch (...) {
        return false;
    }
}

template <typename Reg>
inline ::String current_path(Reg* reg) {
    return reg->copy_string(std::filesystem::current_path().string());
}

inline bool set_current_path(std::string_view path) {
    try {
        std::filesystem::current_path(std::filesystem::path(path));
        return true;
    } catch (...) {
        return false;
    }
}

template <typename Reg>
inline ::String extension(Reg* reg, std::string_view path) {
    return reg->copy_string(std::filesystem::path(path).extension().string());
}

template <typename Reg>
inline ::String parent_path(Reg* reg, std::string_view path) {
    return reg->copy_string(std::filesystem::path(path).parent_path().string());
}

template <typename Reg>
inline ::String stem(Reg* reg, std::string_view path) {
    return reg->copy_string(std::filesystem::path(path).stem().string());
}

// @bpl: pub fs::join: forall ['r: Region, 'a: Region, 'b: Region] (RegionHandle 'r, String 'a, String 'b) -> String 'r
template <typename Reg>
inline ::String join(Reg* reg, std::string_view a, std::string_view b) {
    return reg->copy_string((std::filesystem::path(a) / std::filesystem::path(b)).string());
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
inline ::modules::bapel_core::Optional<::String> read_file(Reg* reg, std::string_view path) {
    std::ifstream file(std::string(path).c_str());
    if (!file.is_open()) {
        return ::modules::bapel_core::Optional<::String>::mk_none(std::monostate{});
    }
    std::ostringstream buffer;
    buffer << file.rdbuf();
    std::string content = buffer.str();
    return ::modules::bapel_core::Optional<::String>::mk_some(reg->copy_string(content));
}

// @bpl: pub fs::write_file: forall ['p: Region, 'c: Region] (String 'p, String 'c) -> bool
inline bool write_file(std::string_view path, std::string_view content) {
    std::ofstream file(std::string(path).c_str());
    if (!file.is_open()) {
        return false;
    }
    file << content;
    return file.good();
}

} // namespace fs
