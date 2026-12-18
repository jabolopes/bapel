implements bapel.compiler.comp

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.fs
  bapel.region
}

pub fn rfind_char ['r: Region](s: String 'r, ch: i8) -> i64 {
  let i = s.size () - 1;
  for i >= 0 {
    if s.at i == ch {
      return i;
    }
    i <- i - 1;
  }
  0 - 1
}

pub type CompModuleFinder ['s: Region] = struct {
  reg: RegionHandle 's,
  modules_by_name: Map 's (String 's) (String 's),
  modules_by_prefix: Map 's (String 's) (String 's)
}

impl ['s: Region] CompModuleFinder 's {
  fn empty(reg: RegionHandle 's) -> CompModuleFinder 's {
    struct {
      reg = reg,
      modules_by_name = Map::mk ['s, String 's, String 's] reg,
      modules_by_prefix = Map::mk ['s, String 's, String 's] reg
    }
  }

  fn add_module ['a: Region, 'b: Region](self: &Self, name: String 'a, pkg: String 'b) -> () {
    self.modules_by_name.insert (String::from_view (self.reg, name), String::from_view (self.reg, pkg));
    ()
  }

  fn add_prefix ['a: Region, 'b: Region](self: &Self, pref: String 'a, pkg: String 'b) -> () {
    self.modules_by_prefix.insert (String::from_view (self.reg, pref), String::from_view (self.reg, pkg));
    ()
  }

  fn lookup_module_by_name ['m: Region](self: &Self, module_id: &ModuleID 'm) -> Optional (String 's) {
    let key = String::from_view (self.reg, module_id.name);
    self.modules_by_name.get (&key)
  }

  fn lookup_module_by_prefix ['m: Region](self: &Self, module_id: &ModuleID 'm) -> Optional (String 's) {
    let name = String::from_view (self.reg, module_id.name);
    let res = Optional::none ();
    let done = false;
    for !done {
      let idx = rfind_char (name, '.');
      if idx < 0 {
        let empty_s: String 's = "";
        name <- empty_s;
      } else {
        name <- name.substr (0, idx);
      }
      match self.modules_by_prefix.get (&name) {
        some v => {
          res <- Optional::some v;
          done <- true;
        },
        none _ => {
          if name.empty () {
            done <- true;
          }
        }
      }
    }
    res
  }

  fn base_source_filename ['r: Region, 'm: Region](self: &Self, reg: RegionHandle 'r, module_id: &ModuleID 'm) -> Filename 'r {
    let pkg: String 's = match self.lookup_module_by_name module_id {
      some v => v,
      none _ => match self.lookup_module_by_prefix module_id {
        some v => v,
        none _ => ""
      }
    };
    let norm = region tmp : Global {
      let to_file = module_id.to_filename tmp;
      let sb = StringBuilder::mk tmp;
      if !(pkg.empty ()) && pkg != "." {
        sb.append pkg;
        sb.append "/";
        ()
      }
      sb.append to_file;
      sb.append ".bpl";
      lexically_normal (reg, sb.freeze ())
    };
    struct { value = norm, pos = Pos::empty () }
  }

  fn impl_source_filename ['r: Region, 'a: Region, 'b: Region](
    self: &Self,
    reg: RegionHandle 'r,
    base_filename: &Filename 'a,
    relative_impl_filename: &Filename 'b
  ) -> Filename 'r {
    let idx = rfind_char (base_filename.value, '/');
    let norm = region tmp : Global {
      let sb = StringBuilder::mk tmp;
      if idx >= 0 {
        sb.append (base_filename.value.substr (0, idx));
        sb.append "/";
        ()
      }
      sb.append relative_impl_filename.value;
      lexically_normal (reg, sb.freeze ())
    };
    struct { value = norm, pos = Pos::empty () }
  }
}
