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

  fn lookup_module_by_name ['m: Region](self: &Self, module_id: &ModuleID 'm) -> Optional stl::string {
    let name_s = stl::string::from_view module_id.name;
    self.modules_by_name.get (&name_s)
  }

  fn lookup_module_by_prefix ['m: Region](self: &Self, module_id: &ModuleID 'm) -> Optional stl::string {
    let name = stl::string::from_view module_id.name;
    let res = Optional::none ();
    let dot = stl::string::from_view ".";
    let done = false;
    for !done {
      let idx = name.rfind (&dot);
      if idx < 0 {
        name <- stl::string::from_view "";
      } else {
        name <- name.substr (0, idx);
      }
      let opt = self.modules_by_prefix.get (&name);
      if opt.has_value () {
        res <- opt;
        done <- true;
      } else if name.empty () {
        done <- true;
      }
    }
    res
  }

  fn base_source_filename ['r: Region, 'm: Region](self: &Self, reg: RegionHandle 'r, module_id: &ModuleID 'm) -> Filename 'r {
    let opt_pkg = self.lookup_module_by_name module_id;
    if !(opt_pkg.has_value ()) {
      opt_pkg <- self.lookup_module_by_prefix module_id;
    }
    let pkg = if opt_pkg.has_value () { opt_pkg.get_value () } else { stl::string::from_view "" };
    let to_file = region tmp : Global {
      let tf = module_id.to_filename tmp;
      stl::string::from_view tf
    };
    let full_path = if pkg.empty () || pkg.view () == "." {
      to_file
    } else {
      let p = pkg;
      p.append "/";
      p.append (to_file.view ());
      p
    };
    full_path.append ".bpl";
    let norm = fs::lexically_normal full_path;
    struct { value = String::from_view (reg, norm.view ()), pos = Pos::empty () }
  }

  fn impl_source_filename ['r: Region, 'a: Region, 'b: Region](
    self: &Self,
    reg: RegionHandle 'r,
    base_filename: &Filename 'a,
    relative_impl_filename: &Filename 'b
  ) -> Filename 'r {
    let base_s = stl::string::from_view base_filename.value;
    let slash = stl::string::from_view "/";
    let idx = base_s.rfind (&slash);
    let full_path = if idx < 0 {
      stl::string::from_view relative_impl_filename.value
    } else {
      let dir = base_s.substr (0, idx);
      dir.append "/";
      dir.append relative_impl_filename.value;
      dir
    };
    let norm = fs::lexically_normal full_path;
    struct { value = String::from_view (reg, norm.view ()), pos = Pos::empty () }
  }
}
