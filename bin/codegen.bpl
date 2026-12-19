implements bin.main

imports {
  bapel.collections
  bapel.compiler.codegen.cpp
  bapel.compiler.comp
  bapel.compiler.ir
  bapel.core
  bapel.fs
  bapel.os
  bapel.region
}

fn mk_session_querier ['s: Region](reg: RegionHandle 's) -> CompQuerier 's {
  let finder = CompModuleFinder::empty reg;
  finder.add_prefix ("", ".");
  CompQuerier::mk (reg, finder)
}

fn print_module_to_file ['m: Region, 'p: Region](
  mod_reg: RegionHandle 'm,
  mod: &IrTypedModule 'm,
  mode: PrinterMode,
  filename: String 'p
) -> bool {
  region codegen_file_reg : Global {
    let content = print_module_to_string_in (mod_reg, codegen_file_reg, mod, mode);
    write_file (filename, content)
  }
}

fn compile_typed_module ['s: Region, 'p: Region](
  reg: RegionHandle 's,
  typed: &IrTypedModule 's,
  output_base: String 'p
) -> i64 {
  let mod = record_anonymous_types_from_module (reg, typed);

  let dot = rfind_char (output_base, '.');
  let base = if dot >= 0 {
    output_base.substr (0, dot)
  } else {
    output_base
  };

  let h_sb = StringBuilder::mk reg;
  h_sb.append base;
  h_sb.append ".h";
  if !print_module_to_file (reg, &mod, variant { PrinterMode mode_public_header = () }, h_sb.freeze ()) {
    return 1;
  }
  let ph_sb = StringBuilder::mk reg;
  ph_sb.append base;
  ph_sb.append "_private.h";
  if !print_module_to_file (reg, &mod, variant { PrinterMode mode_private_header = () }, ph_sb.freeze ()) {
    return 1;
  }
  let cc_sb = StringBuilder::mk reg;
  cc_sb.append base;
  cc_sb.append ".cc";
  if !print_module_to_file (reg, &mod, variant { PrinterMode mode_source = () }, cc_sb.freeze ()) {
    return 1;
  }
  0
}

fn print_query_result ['s: Region](q: &CompSourceFileQuery 's) -> () {
  region tmp : Global {
    for imp in q.file_imports {
      let sb = StringBuilder::mk tmp;
      sb.append "import ";
      sb.append imp.name;
      print [String tmp] (sb.freeze ());
    }
    for im in q.file_impls {
      let sb = StringBuilder::mk tmp;
      sb.append "impl ";
      sb.append im.value;
      print [String tmp] (sb.freeze ());
    }
    for fl in q.file_flags {
      let sb = StringBuilder::mk tmp;
      sb.append "flag ";
      sb.append fl.value;
      print [String tmp] (sb.freeze ());
    }
    for d in q.decls {
      print [String tmp] (d.to_bpl_string (tmp, false));
    }
    ()
  };
  ()
}

fn typechecker_run ['s: Region, 'a: Region](
  q: &CompQuerier 's,
  args: &Vec 'a (String 'a)
) -> (i64, String 's) {
  let input_file: String 'a = "";
  for arg in args {
    if !(arg.starts_with "-") {
      if input_file.empty () {
        input_file <- arg;
      } else {
        let usage: String 's = "Usage: bpl cc <input_file>\n";
        return (1, usage);
      }
    }
  }

  if input_file.empty () {
    let usage: String 's = "Usage: bpl cc <input_file>\n";
    return (1, usage);
  }

  let opts: TypecheckOptions = struct {
    skip_default_context = false,
    skip_term_typechecker = false,
    skip_undefined_term_checks = false
  };
  match comp_typecheck_module_from_file (q, opts, input_file) {
    ok mod => (0, mod.to_bpl_string (q.reg, true)),
    err e => {
      let msg = StringBuilder::mk q.reg;
      msg.append "Failed to typecheck \"";
      msg.append input_file;
      msg.append "\": ";
      msg.append e;
      msg.append "\n";
      (1, msg.freeze ())
    }
  }
}
