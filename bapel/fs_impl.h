#pragma once

#include <algorithm>
#include <filesystem>
#include <fstream>
#include <sstream>
#include <string>
#include <string_view>
#include <vector>

#include "bapel/collections.h"
#include "bapel/core.h"

namespace modules::bapel_fs {

inline bool exists(std::string_view path) {
    return std::filesystem::exists(std::filesystem::path(path));
}

inline bool is_directory(std::string_view path) {
    return std::filesystem::is_directory(std::filesystem::path(path));
}

inline ::modules::bapel_collections::Vec<::modules::bapel_core::String> list_dir(
    bapel::Region* reg, std::string_view path) {
    auto out = ::modules::bapel_collections::inherents::Vec<::modules::bapel_core::String>::mk(reg);
    std::vector<std::string> entries;
    try {
        for (const auto& entry : std::filesystem::directory_iterator(std::filesystem::path(path))) {
            entries.push_back(entry.path().filename().string());
        }
    } catch (...) {
    }
    std::sort(entries.begin(), entries.end());
    for (const auto& name : entries) {
        ::modules::bapel_collections::inherents::Vec<::modules::bapel_core::String>::push(
            ::modules::bapel_core::inherents::Ptr<::modules::bapel_collections::Vec<::modules::bapel_core::String>>::mk(out),
            reg->copy_string(name));
    }
    return out;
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
inline ::modules::bapel_core::String current_path(Reg* reg) {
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
inline ::modules::bapel_core::String extension(Reg* reg, std::string_view path) {
    return reg->copy_string(std::filesystem::path(path).extension().string());
}

template <typename Reg>
inline ::modules::bapel_core::String parent_path(Reg* reg, std::string_view path) {
    return reg->copy_string(std::filesystem::path(path).parent_path().string());
}

template <typename Reg>
inline ::modules::bapel_core::String stem(Reg* reg, std::string_view path) {
    return reg->copy_string(std::filesystem::path(path).stem().string());
}

template <typename Reg>
inline ::modules::bapel_core::String join(Reg* reg, std::string_view a, std::string_view b) {
    return reg->copy_string((std::filesystem::path(a) / std::filesystem::path(b)).string());
}

template <typename Reg>
inline ::modules::bapel_core::String lexically_normal(Reg* reg, std::string_view path) {
    std::string norm = std::filesystem::path(path).lexically_normal().string();
    return reg->copy_string(norm);
}

template <typename Reg>
inline ::modules::bapel_core::Optional<::modules::bapel_core::String> read_file(Reg* reg, std::string_view path) {
    std::ifstream file(std::string(path).c_str());
    if (!file.is_open()) {
        return ::modules::bapel_core::Optional<::modules::bapel_core::String>::mk_none(std::monostate{});
    }
    std::ostringstream buffer;
    buffer << file.rdbuf();
    std::string content = buffer.str();
    return ::modules::bapel_core::Optional<::modules::bapel_core::String>::mk_some(reg->copy_string(content));
}

inline bool write_file(std::string_view path, std::string_view content) {
    std::ofstream file(std::string(path).c_str());
    if (!file.is_open()) {
        return false;
    }
    file << content;
    return file.good();
}

} // namespace modules::bapel_fs

