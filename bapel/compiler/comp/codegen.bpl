implements bapel.compiler.comp

imports {
  bapel.collections
  bapel.compiler.codegen.cpp
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.fs
  bapel.region
}

scope ['s: Region] {
  pub fn mk_session_querier(reg: RegionHandle 's) -> CompQuerier 's {
    let finder = CompModuleFinder.empty reg;
    finder.add_prefix ("", ".");
    CompQuerier.mk (reg, finder)
  }

  pub fn mk_session_querier_with_dep_map(reg: RegionHandle 's, dep_map_file: String) -> CompQuerier 's {
    let finder = CompModuleFinder.empty reg;
    finder.add_prefix ("", ".");
    if !(dep_map_file.empty ()) {
      region tmp : Global {
        match read_file (tmp, dep_map_file) {
          some content => {
            let n = content.size ();
            let i: i64 = 0;
            for i < n {
              let nl = content.find ("\n", i);
              let end = if nl < 0 { n } else { nl };
              let line = content.substr (i, end - i);
              let eq = line.find ("=", 0);
              if eq > 0 {
                let mod_name = line.substr (0, eq);
                let file_path = line.substr (eq + 1, line.size () - eq - 1);
                finder.add_file (mod_name, file_path);
              }
              i <- end + 1;
            }
          },
          none _ => ()
        }
      };
    }
    CompQuerier.mk (reg, finder)
  }

  fn print_module_to_file(
    mod_reg: RegionHandle 's,
    mod: &IrTypedModule 's,
    mode: PrinterMode,
    filename: String
  ) -> bool {
    region codegen_file_reg : Global {
      let content = print_module_to_string_in (mod_reg, codegen_file_reg, mod, mode);
      write_file (filename, content)
    }
  }

  pub fn compile_typed_module(
    reg: RegionHandle 's,
    typed: &IrTypedModule 's,
    output_base: String
  ) -> i64 {
    let mod = *typed;

    let dot = rfind_char (output_base, '.');
    let base = if dot >= 0 {
      output_base.substr (0, dot)
    } else {
      output_base
    };

    let h_sb = StringBuilder.mk reg;
    h_sb.append base;
    h_sb.append ".h";
    if !print_module_to_file (reg, &mod, PrinterMode.mode_public_header (), h_sb.freeze ()) {
      return 1;
    }
    let cc_sb = StringBuilder.mk reg;
    cc_sb.append base;
    cc_sb.append ".cc";
    if !print_module_to_file (reg, &mod, PrinterMode.mode_source (), cc_sb.freeze ()) {
      return 1;
    }
    0
  }
}
