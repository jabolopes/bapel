implements bin.main

imports {
  bapel.collections
  bapel.compiler.codegen.cpp
  bapel.compiler.comp
  bapel.compiler.ir
  bapel.core
  bapel.fs
  bapel.region
}

scope ['s: Region] {
  fn mk_session_querier(reg: RegionHandle 's) -> CompQuerier 's {
    let finder = CompModuleFinder.empty reg;
    finder.add_prefix ("", ".");
    CompQuerier.mk (reg, finder)
  }

  fn getSubArgs(reg: RegionHandle 's, args: &Vec 's (String 's), start: i64) -> Vec 's (String 's) {
    let sub = Vec.mk reg;
    let n = args.size ();
    for i in Range.mk (start, n) {
      sub.push (args.get i);
    }
    sub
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

  fn compile_typed_module(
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
