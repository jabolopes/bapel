implements bapel.compiler.comp

imports {
  bapel.core
  bapel.stl
  bapel.compiler.ir
}

pub type CompModuleFinder = struct {
  modules_by_name: Map String String,
  modules_by_prefix: Map String String
}

impl CompModuleFinder {
  fn mk(by_name: Map String String, by_prefix: Map String String) -> CompModuleFinder {
    struct {
      modules_by_name = by_name,
      modules_by_prefix = by_prefix
    }
  }

  fn empty() -> CompModuleFinder {
    CompModuleFinder::mk (Map::mk [String, String] (), Map::mk [String, String] ())
  }

  fn add_module(self: &Self, name: String, pkg: String) -> () {
    (*self).modules_by_name.insert (name, pkg);
  }

  fn add_prefix(self: &Self, pref: String, pkg: String) -> () {
    (*self).modules_by_prefix.insert (pref, pkg);
  }

  fn lookup_module_by_name(self: &Self, module_id: &ModuleID) -> Optional String {
    (*self).modules_by_name.get (&((*module_id).name))
  }

  fn lookup_module_by_prefix(self: &Self, module_id: &ModuleID) -> Optional String {
    let name: String = (*module_id).name;
    let res: Optional String = Optional::none [String] ();
    let dot: String = String::from_view ".";
    let done: bool = false;
    for !done {
      let idx: i64 = name.rfind (&dot);
      if idx < 0 {
        name <- String::from_view "";
      } else {
        name <- name.substr (0, idx);
      }
      let opt: Optional String = (*self).modules_by_prefix.get (&name);
      if opt.has_value () {
        res <- opt;
        done <- true;
        ()
      } else if name.empty () {
        done <- true;
        ()
      }
    }
    res
  }

  fn base_source_filename(self: &Self, module_id: &ModuleID) -> Filename {
    let opt_pkg: Optional String = self.lookup_module_by_name module_id;
    if !(opt_pkg.has_value ()) {
      opt_pkg <- self.lookup_module_by_prefix module_id;
    }
    let pkg: String = if opt_pkg.has_value () { opt_pkg.get_value () } else { String::from_view "" };
    let to_file: String = module_id.to_filename ();
    let full_path: String = if pkg.empty () || pkg.view () == "." {
      to_file
    } else {
      let p: String = pkg;
      p.append "/";
      p.append (to_file.view ());
      p
    };
    full_path.append ".bpl";
    let norm: String = fs::lexically_normal full_path;
    struct { value = norm, pos = Pos::empty () }
  }

  fn impl_source_filename(self: &Self, base_filename: &Filename, relative_impl_filename: &Filename) -> Filename {
    let slash: String = String::from_view "/";
    let idx: i64 = (*base_filename).value.rfind (&slash);
    let full_path: String = if idx < 0 {
      (*relative_impl_filename).value
    } else {
      let dir: String = (*base_filename).value.substr (0, idx);
      dir.append "/";
      dir.append ((*relative_impl_filename).value.view ());
      dir
    };
    let norm: String = fs::lexically_normal full_path;
    struct { value = norm, pos = Pos::empty () }
  }
}
