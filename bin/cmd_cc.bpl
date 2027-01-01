implements bin.main

imports {
  bapel.collections
  bapel.compiler.comp
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.os
  bapel.region
}

scope ['r: Region] {
  fn cmd_cc(reg: RegionHandle 'r, args: &Vec 'r (String 'r), showStats: bool) -> i32 {
    let subArgs = getSubArgs (reg, args, 2);
    let depMapFile: String 'r = "";
    let outputBase: String 'r = "";
    let inputFile: String 'r = "";
    let n = subArgs.size ();
    let i: i64 = 0;
    for i < n {
      let arg = subArgs.get i;
      if String.eq (arg, "--dep-map") && i + 1 < n {
        i <- i + 1;
        depMapFile <- subArgs.get i;
      } else if String.eq (arg, "-o") && i + 1 < n {
        i <- i + 1;
        outputBase <- subArgs.get i;
      } else if !(arg.starts_with "-") {
        if inputFile.empty () {
          inputFile <- arg;
        } else {
          print "Usage: bpl cc [--dep-map <file>] [-o <output_base>] <input_file>";
          return 1;
        }
      }
      i <- i + 1;
    }

    if inputFile.empty () {
      print "Usage: bpl cc [--dep-map <file>] [-o <output_base>] <input_file>";
      return 1;
    }

    let t0 = monotonic_now_ns ();
    let cc_rc: i32 = region session_reg : Global {
      let session = mk_session_querier_with_dep_map (session_reg, depMapFile);
      let opts = struct TypecheckOptions {
        skip_default_context = false,
        skip_term_typechecker = false,
        skip_undefined_term_checks = false
      };
      match comp_typecheck_module_from_file (&session, opts, inputFile) {
        ok mod => {
          if outputBase.empty () {
            print (mod.to_bpl_string (session_reg, true));
            0
          } else {
            i64_to_i32 (compile_typed_module (session_reg, &mod, outputBase))
          }
        },
        err e => {
          let msg = StringBuilder.mk session_reg;
          msg.append "Failed to typecheck \"";
          msg.append inputFile;
          msg.append "\": ";
          msg.append e;
          msg.append "\n";
          print (msg.freeze ());
          1
        }
      }
    };
    let t1 = monotonic_now_ns ();
    if showStats {
      let ms = (t1 - t0) / 1000000;
      eprint (format_string (reg, "PHASE cc ms={ms}"));
    }
    cc_rc
  }
}
