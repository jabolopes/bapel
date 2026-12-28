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
    let t0 = monotonic_now_ns ();
    let cc_rc: i32 = region session_reg : Global {
      let session = mk_session_querier session_reg;
      let (cc_code, cc_out) = typechecker_run (&session, &subArgs);
      print cc_out;
      i64_to_i32 cc_code
    };
    let t1 = monotonic_now_ns ();
    if showStats {
      let ms = (t1 - t0) / 1000000;
      let sb = StringBuilder.mk reg;
      format (&sb, "PHASE cc ms={ms}");
      eprint (sb.freeze ());
    }
    cc_rc
  }
}

scope ['s: Region, 'p: Region] {
  fn typechecker_run(
    q: &CompQuerier 's,
    args: &Vec 'p (String 'p)
  ) -> (i64, String 's) {
    let input_file: String 'p = "";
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

    let opts = struct TypecheckOptions {
      skip_default_context = false,
      skip_term_typechecker = false,
      skip_undefined_term_checks = false
    };
    match comp_typecheck_module_from_file (q, opts, input_file) {
      ok mod => (0, mod.to_bpl_string (q.reg, true)),
      err e => {
        let msg = StringBuilder.mk q.reg;
        msg.append "Failed to typecheck \"";
        msg.append input_file;
        msg.append "\": ";
        msg.append e;
        msg.append "\n";
        (1, msg.freeze ())
      }
    }
  }
}
