#pragma once

#include <filesystem>
#include <fstream>
#include <sstream>
#include <string>
#include <string_view>

namespace modules::bapel_fs {

// @bpl: pub exists: forall ['p: Region] String 'p -> bool
inline bool exists(std::string_view path) {
    return std::filesystem::exists(std::filesystem::path(path));
}

// @bpl: pub create_directories: forall ['p: Region] String 'p -> bool
inline bool create_directories(std::string_view path) {
    try {
        std::filesystem::create_directories(std::filesystem::path(path));
        return true;
    } catch (...) {
        return false;
    }
}

// @bpl: pub remove: forall ['p: Region] String 'p -> bool
inline bool remove(std::string_view path) {
    try {
        return std::filesystem::remove(std::filesystem::path(path));
    } catch (...) {
        return false;
    }
}

// @bpl: pub copy: forall ['a: Region, 'b: Region] (String 'a, String 'b) -> bool
inline bool copy(std::string_view src, std::string_view dst) {
    try {
        std::filesystem::copy(std::filesystem::path(src), std::filesystem::path(dst),
                              std::filesystem::copy_options::overwrite_existing);
        return true;
    } catch (...) {
        return false;
    }
}

// @bpl: pub current_path: forall ['r: Region] RegionHandle 'r -> String 'r
template <typename Reg>
inline ::String current_path(Reg* reg) {
    return reg->copy_string(std::filesystem::current_path().string());
}

// @bpl: pub set_current_path: forall ['p: Region] String 'p -> bool
inline bool set_current_path(std::string_view path) {
    try {
        std::filesystem::current_path(std::filesystem::path(path));
        return true;
    } catch (...) {
        return false;
    }
}

// @bpl: pub extension: forall ['r: Region, 'p: Region] (RegionHandle 'r, String 'p) -> String 'r
template <typename Reg>
inline ::String extension(Reg* reg, std::string_view path) {
    return reg->copy_string(std::filesystem::path(path).extension().string());
}

// @bpl: pub parent_path: forall ['r: Region, 'p: Region] (RegionHandle 'r, String 'p) -> String 'r
template <typename Reg>
inline ::String parent_path(Reg* reg, std::string_view path) {
    return reg->copy_string(std::filesystem::path(path).parent_path().string());
}

// @bpl: pub stem: forall ['r: Region, 'p: Region] (RegionHandle 'r, String 'p) -> String 'r
template <typename Reg>
inline ::String stem(Reg* reg, std::string_view path) {
    return reg->copy_string(std::filesystem::path(path).stem().string());
}

// @bpl: pub join: forall ['r: Region, 'a: Region, 'b: Region] (RegionHandle 'r, String 'a, String 'b) -> String 'r
template <typename Reg>
inline ::String join(Reg* reg, std::string_view a, std::string_view b) {
    return reg->copy_string((std::filesystem::path(a) / std::filesystem::path(b)).string());
}

// @bpl: pub lexically_normal: forall ['r: Region, 'p: Region] (RegionHandle 'r, String 'p) -> String 'r
template <typename Reg>
inline ::String lexically_normal(Reg* reg, std::string_view path) {
    std::string norm = std::filesystem::path(path).lexically_normal().string();
    return reg->copy_string(norm);
}

// @bpl: pub read_file: forall ['r: Region, 'p: Region] (RegionHandle 'r, String 'p) -> Optional (String 'r)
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

// @bpl: pub write_file: forall ['p: Region, 'c: Region] (String 'p, String 'c) -> bool
inline bool write_file(std::string_view path, std::string_view content) {
    std::ofstream file(std::string(path).c_str());
    if (!file.is_open()) {
        return false;
    }
    file << content;
    return file.good();
}

} // namespace modules::bapel_fs

// Temporary 1-cycle bootstrap bridge for print_ffi_decls (removed at end of Phase 0).
using ::modules::bapel_fs::exists;
using ::modules::bapel_fs::create_directories;
using ::modules::bapel_fs::remove;
using ::modules::bapel_fs::copy;
using ::modules::bapel_fs::current_path;
using ::modules::bapel_fs::set_current_path;
using ::modules::bapel_fs::extension;
using ::modules::bapel_fs::parent_path;
using ::modules::bapel_fs::stem;
using ::modules::bapel_fs::join;
using ::modules::bapel_fs::lexically_normal;
using ::modules::bapel_fs::read_file;
using ::modules::bapel_fs::write_file;
