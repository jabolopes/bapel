implements bin.main

imports {
  bapel.compiler.codegen.cpp
  bapel.compiler.comp
  bapel.compiler.ir
  bapel.core
  bapel.os
  bapel.region
  bapel.stl
}

fn mk_session_querier ['s: Region](reg: RegionHandle 's) -> CompQuerier 's {
  let finder = CompModuleFinder::empty ();
  finder.add_prefix (stl::string::from_view "", stl::string::from_view ".");
  CompQuerier::mk (reg, finder)
}

fn format_cpp_file(filename: &stl::string) -> () {
  let args = stl::vector::mk [stl::string] ();
  args.push_back (stl::string::from_view "-i");
  args.push_back (*filename);
  let _ = os::exec (stl::string::from_view "clang-format", args);
  ()
}

fn print_module_to_file ['m: Region](
  mod_reg: RegionHandle 'm,
  mod: &IrTypedModule 'm,
  mode: PrinterMode,
  filename: stl::string
) -> bool {
  let content = print_module_to_string (mod_reg, mod, mode);
  if !(fs::write_file (&filename, content)) {
    return false;
  }
  format_cpp_file (&filename);
  true
}

fn compile_typed_module ['s: Region](
  reg: RegionHandle 's,
  typed: &IrTypedModule 's,
  output_base: stl::string
) -> i64 {
  let mod = record_anonymous_types_from_module (reg, typed);

  let dot_s = stl::string::from_view ".";
  let dot = output_base.rfind (&dot_s);
  let base = if dot >= 0 {
    output_base.substr (0, dot)
  } else {
    output_base
  };

  let h_path = base;
  h_path.append ".h";
  if !print_module_to_file (reg, &mod, variant { PrinterMode mode_public_header = () }, h_path) {
    return 1;
  }
  let ph_path = base;
  ph_path.append "_private.h";
  if !print_module_to_file (reg, &mod, variant { PrinterMode mode_private_header = () }, ph_path) {
    return 1;
  }
  let cc_path = base;
  cc_path.append ".cc";
  if !print_module_to_file (reg, &mod, variant { PrinterMode mode_source = () }, cc_path) {
    return 1;
  }
  0
}

fn print_query_result ['s: Region](q: &CompSourceFileQuery 's) -> () {
  let imn = q.file_imports.size ();
  let imi = 0;
  for imi < imn {
    let imp = q.file_imports.get imi;
    let s = stl::string::from_view "import ";
    s.append (imp.name.view ());
    core::print [stl::string] s;
    imi <- imi + 1;
  }
  let in_n = q.file_impls.size ();
  let ii = 0;
  for ii < in_n {
    let im = q.file_impls.get ii;
    let s = stl::string::from_view "impl ";
    s.append (im.value.view ());
    core::print [stl::string] s;
    ii <- ii + 1;
  }
  let fn_n = q.file_flags.size ();
  let fi = 0;
  for fi < fn_n {
    let fl = q.file_flags.get fi;
    let s = stl::string::from_view "flag ";
    s.append (fl.value.view ());
    core::print [stl::string] s;
    fi <- fi + 1;
  }
  let dn = q.decls.size ();
  let di = 0;
  for di < dn {
    let d = q.decls.get di;
    region tmp : Global {
      core::print [String tmp] (d.to_bpl_string (tmp, false));
      ()
    };
    di <- di + 1;
  }
}

fn typechecker_run ['s: Region](
  q: &CompQuerier 's,
  args: stl::vector stl::string
) -> (i64, stl::string) {
  let input_file = stl::string::from_view "";
  let n = args.size ();
  let i = 0;
  for i < n {
    let arg = args.get i;
    let av = arg.view ();
    if !(av.starts_with "-") {
      if input_file.empty () {
        input_file <- arg;
      } else {
        return (1, stl::string::from_view "Usage: bpl cc <input_file>\n");
      }
    }
    i <- i + 1;
  }

  if input_file.empty () {
    return (1, stl::string::from_view "Usage: bpl cc <input_file>\n");
  }

  let opts: TypecheckOptions = struct {
    skip_default_context = false,
    skip_term_typechecker = false,
    skip_undefined_term_checks = false
  };
  match comp_typecheck_module_from_file (q, opts, input_file.view ()) {
    ok mod => (0, stl::string::from_view (mod.to_bpl_string (q.reg, true))),
    err e => {
      let msg = stl::string::from_view "Failed to typecheck \"";
      msg.append (input_file.view ());
      msg.append "\": ";
      msg.append (e.view ());
      msg.append "\n";
      (1, msg)
    }
  }
}
