implements bapel.compiler.comp

imports {
  bapel.core
  bapel.stl
  bapel.compiler.ir
}

pub type CompModuleFinder = struct {
  modules_by_name: stl::map stl::string stl::string,
  modules_by_prefix: stl::map stl::string stl::string
}

impl CompModuleFinder {
  fn mk(by_name: stl::map stl::string stl::string, by_prefix: stl::map stl::string stl::string) -> CompModuleFinder {
    struct {
      modules_by_name = by_name,
      modules_by_prefix = by_prefix
    }
  }

  fn empty() -> CompModuleFinder {
    CompModuleFinder::mk (stl::map::mk [stl::string, stl::string] (), stl::map::mk [stl::string, stl::string] ())
  }

  fn add_module(self: &Self, name: stl::string, pkg: stl::string) -> () {
    self.modules_by_name.insert (name, pkg);
  }

  fn add_prefix(self: &Self, pref: stl::string, pkg: stl::string) -> () {
    self.modules_by_prefix.insert (pref, pkg);
  }

  fn lookup_module_by_name(self: &Self, module_id: &ModuleID) -> Optional stl::string {
    self.modules_by_name.get (&(module_id.name))
  }

  fn lookup_module_by_prefix(self: &Self, module_id: &ModuleID) -> Optional stl::string {
    let name: stl::string = module_id.name;
    let res: Optional stl::string = Optional::none [stl::string] ();
    let dot: stl::string = stl::string::from_view ".";
    let done: bool = false;
    for !done {
      let idx: i64 = name.rfind (&dot);
      if idx < 0 {
        name <- stl::string::from_view "";
      } else {
        name <- name.substr (0, idx);
      }
      let opt: Optional stl::string = self.modules_by_prefix.get (&name);
      if opt.has_value () {
        res <- opt;
        done <- true;
      } else if name.empty () {
        done <- true;
      }
    }
    res
  }

  fn base_source_filename(self: &Self, module_id: &ModuleID) -> Filename {
    let opt_pkg: Optional stl::string = self.lookup_module_by_name module_id;
    if !(opt_pkg.has_value ()) {
      opt_pkg <- self.lookup_module_by_prefix module_id;
    }
    let pkg: stl::string = if opt_pkg.has_value () { opt_pkg.get_value () } else { stl::string::from_view "" };
    let to_file: stl::string = module_id.to_filename ();
    let full_path: stl::string = if pkg.empty () || pkg.view () == "." {
      to_file
    } else {
      let p: stl::string = pkg;
      p.append "/";
      p.append (to_file.view ());
      p
    };
    full_path.append ".bpl";
    let norm: stl::string = fs::lexically_normal full_path;
    struct { value = norm, pos = Pos::empty () }
  }

  fn impl_source_filename(self: &Self, base_filename: &Filename, relative_impl_filename: &Filename) -> Filename {
    let slash: stl::string = stl::string::from_view "/";
    let idx: i64 = base_filename.value.rfind (&slash);
    let full_path: stl::string = if idx < 0 {
      relative_impl_filename.value
    } else {
      let dir: stl::string = base_filename.value.substr (0, idx);
      dir.append "/";
      dir.append (relative_impl_filename.value.view ());
      dir
    };
    let norm: stl::string = fs::lexically_normal full_path;
    struct { value = norm, pos = Pos::empty () }
  }
}
