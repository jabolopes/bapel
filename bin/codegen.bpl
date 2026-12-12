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
  if !(fs::write_file (&filename, &content)) {
    return false;
  }
  format_cpp_file (&filename);
  true
}

fn compile_module ['s: Region](
  q: &CompQuerier 's,
  base_file: stl::string,
  output_base: stl::string
) -> i64 {
  let opts: TypecheckOptions = struct {
    skip_default_context = false,
    skip_term_typechecker = false,
    skip_undefined_term_checks = false
  };
  let typed = match comp_typecheck_module_from_file (q, opts, base_file.view ()) {
    ok m => m,
    err e => {
      let msg = stl::string::from_view "Typecheck error in ";
      msg.append (base_file.view ());
      msg.append ":\n";
      msg.append (e.view ());
      msg.append "\n";
      core::eprint [stl::string] msg;
      return 1;
    }
  };
  let mod = record_anonymous_types_from_module (q.reg, &typed);

  let dot_s = stl::string::from_view ".";
  let dot = output_base.rfind (&dot_s);
  let base = if dot >= 0 {
    output_base.substr (0, dot)
  } else {
    output_base
  };

  let h_path = base;
  h_path.append ".h";
  if !print_module_to_file (q.reg, &mod, variant { PrinterMode mode_public_header = () }, h_path) {
    return 1;
  }
  let ph_path = base;
  ph_path.append "_private.h";
  if !print_module_to_file (q.reg, &mod, variant { PrinterMode mode_private_header = () }, ph_path) {
    return 1;
  }
  let cc_path = base;
  cc_path.append ".cc";
  if !print_module_to_file (q.reg, &mod, variant { PrinterMode mode_source = () }, cc_path) {
    return 1;
  }
  0
}

fn escape_newlines ['r: Region](reg: RegionHandle 'r, s: StringView) -> String 'r {
  let src = String::from_view (reg, s);
  let sb = StringBuilder::mk reg;
  let slen = src.size ();
  let pos = 0;
  for pos < slen {
    let idx = src.find ("\n", pos);
    if idx < 0 {
      let rem = src.substr (pos, slen - pos);
      sb.append (rem.view ());
      pos <- slen;
    } else {
      if idx > pos {
        let chunk = src.substr (pos, idx - pos);
        sb.append (chunk.view ());
        ()
      }
      sb.append "\\n";
      pos <- idx + 1;
    }
  }
  sb.freeze ()
}

fn typechecker_run ['s: Region](
  q: &CompQuerier 's,
  args: stl::vector stl::string
) -> (i64, stl::string) {
  let format = stl::string::from_view "flat";
  let input_file = stl::string::from_view "";
  let n = args.size ();
  let i = 0;
  for i < n {
    let arg = args.get i;
    let av = arg.view ();
    if av.starts_with "-format=" {
      format <- arg.substr (8, arg.size () - 8);
    } else if av.starts_with "--format=" {
      format <- arg.substr (9, arg.size () - 9);
    } else if av == "-format" || av == "--format" {
      if i + 1 < n {
        i <- i + 1;
        format <- args.get i;
      }
    } else if !(av.starts_with "-") {
      if input_file.empty () {
        input_file <- arg;
      } else {
        return (1, stl::string::from_view "Usage: typechecker [-format=flat] <input_file>\n");
      }
    }
    i <- i + 1;
  }

  if input_file.empty () {
    return (1, stl::string::from_view "Usage: typechecker [-format=flat] <input_file>\n");
  }

  let opts: TypecheckOptions = struct {
    skip_default_context = false,
    skip_term_typechecker = false,
    skip_undefined_term_checks = false
  };
  let mod = match comp_typecheck_module_from_file (q, opts, input_file.view ()) {
    ok m => m,
    err e => {
      let msg = stl::string::from_view "Failed to typecheck \"";
      msg.append (input_file.view ());
      msg.append "\": ";
      msg.append (e.view ());
      msg.append "\n";
      return (1, msg);
    }
  };

  region tmp : Global {
    let out = StringBuilder::mk tmp;
    if format.view () == "flat" {
      out.append "MODULE ";
      out.append (mod.module_id.name.view ());
      out.append "\nCASE base\n";

      let imn = mod.mod_imports.size ();
      let imi = 0;
      for imi < imn {
        let imp = mod.mod_imports.get imi;
        out.append "IMPORT ";
        out.append (imp.module_id.name.view ());
        out.append "\n";
        imi <- imi + 1;
      }

      let in_n = mod.mod_impls.size ();
      let ii = 0;
      for ii < in_n {
        let im = mod.mod_impls.get ii;
        out.append "IMPL ";
        out.append (im.relative_filename.value.view ());
        out.append "\n";
        ii <- ii + 1;
      }

      let dn = mod.decls.size ();
      let di = 0;
      for di < dn {
        let d = mod.decls.get di;
        let ds = d.to_bpl_string false;
        let esc = escape_newlines (tmp, ds.view ());
        out.append "DECL ";
        out.append (esc.view ());
        out.append "\nDECL_DEF ";
        if d.export_flag { out.append "1 "; } else { out.append "0 "; }
        let did = d.id ();
        out.append (did.view ());
        out.append " ";
        out.append (esc.view ());
        out.append "\n";
        di <- di + 1;
      }

      let tin = mod.trait_impls.size ();
      let tii = 0;
      for tii < tin {
        let ti = mod.trait_impls.get tii;
        let ts = ti.to_bpl_string false;
        let esc = escape_newlines (tmp, ts.view ());
        out.append "TRAIT_IMPL ";
        out.append (esc.view ());
        out.append "\nTRAIT_DEF ";
        let tt_s = ir_type_to_string (&(ti.trait_type));
        let tt_esc = escape_newlines (tmp, tt_s.view ());
        let tn_s = ir_type_to_string (&(ti.type_name));
        let tn_esc = escape_newlines (tmp, tn_s.view ());
        out.append (tt_esc.view ());
        out.append " ";
        out.append (tn_esc.view ());
        out.append " ";
        out.append (esc.view ());
        out.append "\n";
        tii <- tii + 1;
      }

      let fn_n = mod.functions.size ();
      let fi = 0;
      for fi < fn_n {
        let f = mod.functions.get fi;
        let fs = f.to_bpl_string false;
        let esc = escape_newlines (tmp, fs.view ());
        out.append "FUNC ";
        out.append (esc.view ());
        out.append "\nFUNC_DEF ";
        if f.export_flag { out.append "1 "; } else { out.append "0 "; }
        out.append (f.id.view ());
        out.append " ";
        out.append (esc.view ());
        out.append "\n";
        fi <- fi + 1;
      }
    }
    (0, out.to_string ())
  }
}
