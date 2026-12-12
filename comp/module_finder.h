#pragma once

#include "bapel/compiler/comp.h"
#include "bin/ir_base.h"

#include <map>
#include <string>
#include <utility>

namespace comp {

class ModuleFinder {
 public:
  ModuleFinder() : inner_(::inherents::CompModuleFinder::empty()) {}
  ModuleFinder(std::map<std::string, std::string> by_name, std::map<std::string, std::string> by_prefix)
      : inner_(::inherents::CompModuleFinder::mk(std::move(by_name), std::move(by_prefix))) {}

  bool lookup_module_by_name(const ir::ModuleID& module_id, std::string& out_pkg) const {
    auto opt = ::inherents::CompModuleFinder::lookup_module_by_name(
        const_cast<::CompModuleFinder*>(&inner_), const_cast<::ModuleID*>(&module_id));
    if (opt.has_value()) {
      out_pkg = std::move(*opt);
      return true;
    }
    return false;
  }

  bool lookup_module_by_prefix(const ir::ModuleID& module_id, std::string& out_pkg) const {
    auto opt = ::inherents::CompModuleFinder::lookup_module_by_prefix(
        const_cast<::CompModuleFinder*>(&inner_), const_cast<::ModuleID*>(&module_id));
    if (opt.has_value()) {
      out_pkg = std::move(*opt);
      return true;
    }
    return false;
  }

  ir::Filename base_source_filename(const ir::ModuleID& module_id) const {
    return ::inherents::CompModuleFinder::base_source_filename(
        const_cast<::CompModuleFinder*>(&inner_), const_cast<::ModuleID*>(&module_id));
  }

  ir::Filename impl_source_filename(const ir::Filename& base_filename, const ir::Filename& relative_impl_filename) const {
    return ::inherents::CompModuleFinder::impl_source_filename(
        const_cast<::CompModuleFinder*>(&inner_),
        const_cast<::Filename*>(&base_filename),
        const_cast<::Filename*>(&relative_impl_filename));
  }

  void add_module(const std::string& name, const std::string& pkg) {
    ::inherents::CompModuleFinder::add_module(&inner_, name, pkg);
  }

  void add_prefix(const std::string& prefix, const std::string& pkg) {
    ::inherents::CompModuleFinder::add_prefix(&inner_, prefix, pkg);
  }

  const ::CompModuleFinder& inner() const { return inner_; }

 private:
  ::CompModuleFinder inner_;
};

} // namespace comp
