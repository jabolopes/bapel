implements bapel.compiler.comp

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.fs
  bapel.region
}

pub fn rfind_char(s: String, ch: i8) -> i64 {
  let i = s.size () - 1;
  for i >= 0 {
    if s.at i == ch {
      return i;
    }
    i <- i - 1;
  }
  0 - 1
}

scope ['s: Region] {
pub type CompModuleFinder = struct {
  reg: RegionHandle 's,
  modules_by_file: Map 's (String 's) (String 's),
  modules_by_name: Map 's (String 's) (String 's),
  modules_by_prefix: Map 's (String 's) (String 's)
}

impl CompModuleFinder 's {
  fn empty(reg: RegionHandle 's) -> CompModuleFinder 's {
    struct CompModuleFinder {
      reg = reg,
      modules_by_file = Map.mk reg,
      modules_by_name = Map.mk reg,
      modules_by_prefix = Map.mk reg
    }
  }

  fn add_file(self: &Self, name: String, filepath: String) -> () {
    self.modules_by_file.insert (name.clone_into self.reg, filepath.clone_into self.reg);
  }

  fn add_module(self: &Self, name: String, pkg: String) -> () {
    self.modules_by_name.insert (name.clone_into self.reg, pkg.clone_into self.reg);
  }

  fn add_prefix(self: &Self, pref: String, pkg: String) -> () {
    self.modules_by_prefix.insert (pref.clone_into self.reg, pkg.clone_into self.reg);
  }

  fn lookup_module_by_name(self: &Self, module_id: &ModuleID) -> Optional (String 's) {
    let key = module_id.name.clone_into self.reg;
    self.modules_by_name.get &key
  }

  fn lookup_module_by_prefix(self: &Self, module_id: &ModuleID) -> Optional (String 's) {
    let name = module_id.name.clone_into self.reg;
    for {
      let idx = rfind_char (name, '.');
      if idx < 0 {
        let empty_s: String 's = "";
        name <- empty_s;
      } else {
        name <- name.substr (0, idx);
      }
      if self.modules_by_prefix.get &name is some v {
        return Optional.some v;
      }
      if name.empty () {
        return Optional.none ();
      }
    }
    Optional.none ()
  }

  fn base_source_filename ['r: Region](self: &Self, reg: RegionHandle 'r, module_id: &ModuleID) -> Filename 'r {
    let key = module_id.name.clone_into self.reg;
    if self.modules_by_file.get &key is some f {
      return struct Filename { value = f.clone_into reg, pos = Pos.empty () };
    }
    let pkg: String 's = match {
      self.lookup_module_by_name module_id is some v => v,
      self.lookup_module_by_prefix module_id is some v => v,
      _ => ""
    };
    let norm = region tmp : Global {
      let to_file = module_id.to_filename tmp;
      let sb = StringBuilder.mk tmp;
      if !(pkg.empty ()) && pkg != "." {
        sb.append pkg;
        sb.append "/";
      }
      sb.append to_file;
      sb.append ".bpl";
      lexically_normal (reg, sb.freeze ())
    };
    struct Filename { value = norm, pos = Pos.empty () }
  }

  fn impl_source_filename ['r: Region](
    self: &Self,
    reg: RegionHandle 'r,
    base_filename: &Filename,
    relative_impl_filename: &Filename
  ) -> Filename 'r {
    let idx = rfind_char (base_filename.value, '/');
    let norm = region tmp : Global {
      let sb = StringBuilder.mk tmp;
      if idx >= 0 {
        sb.append (base_filename.value.substr (0, idx));
        sb.append "/";
      }
      sb.append relative_impl_filename.value;
      lexically_normal (reg, sb.freeze ())
    };
    struct Filename { value = norm, pos = Pos.empty () }
  }
}
}
