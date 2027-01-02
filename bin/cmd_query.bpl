implements bin.main

imports {
  bapel.collections
  bapel.compiler.comp
  bapel.compiler.ir
  bapel.compiler.normalize
  bapel.core
  bapel.format
  bapel.fs
  bapel.region
}

fn print_query_result(q: &CompSourceFileQuery) -> () {
  region tmp : Global {
    for imp in q.file_imports {
      let sb = StringBuilder.mk tmp;
      sb.append "import ";
      sb.append imp.name;
      print (sb.freeze ());
    }
    for im in q.file_impls {
      let sb = StringBuilder.mk tmp;
      sb.append "impl ";
      sb.append im.value;
      print (sb.freeze ());
    }
    for fl in q.file_flags {
      let sb = StringBuilder.mk tmp;
      sb.append "flag ";
      sb.append fl.value;
      print (sb.freeze ());
    }
    for d in q.decls {
      print (d.to_bpl_string (tmp, false));
    }
    ()
  };
  ()
}

fn cmd_query(args: &Vec String) -> i32 {
  if args.size () < 3 {
    print "usage: bpl query <input>";
    return 1;
  }
  let input = args.get 2;
  let is_file = exists input || input.starts_with "./" || input.ends_with ".bpl";
  region qreg : Global {
    if is_file {
      match comp_query_source_file (qreg, input) {
        ok res => { print_query_result &res; 0 },
        err e => { eprint e; 1 }
      }
    } else {
      let session = mk_session_querier qreg;
      let mid = struct ModuleID { name = input.clone_into qreg, pos = Pos.empty () };
      match session.query_module &mid {
        ok res => { print_query_result &res; 0 },
        err e => { eprint e; 1 }
      }
    }
  }
}
