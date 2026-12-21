module tests.query_test

// TODO: Return Result instead of i32 from test functions, and assert on the
// actual query output (exports, decls, imports) rather than just non-empty.

imports {
  bapel.collections
  bapel.compiler.comp
  bapel.compiler.ir
  bapel.compiler.normalize
  bapel.core
  bapel.region
}

fn test_query_bpl_file () -> i32 {
  region qreg : Global {
    match comp_query_source_file (qreg, "./bapel/core.bpl") {
      ok res => {
        if res.decls.size () == 0 {
          eprint [String Static] "FAIL: query ./bapel/core.bpl returned no decls";
          1
        } else {
          0
        }
      },
      err e => {
        eprint [String Static] "FAIL: query ./bapel/core.bpl failed:";
        eprint [String qreg] e;
        1
      }
    }
  }
}

fn test_query_header_file () -> i32 {
  region qreg : Global {
    match comp_query_source_file (qreg, "./bapel/core_impl.h") {
      ok _ => 0,
      err e => {
        eprint [String Static] "FAIL: query ./bapel/core_impl.h failed:";
        eprint [String qreg] e;
        1
      }
    }
  }
}

fn test_query_module () -> i32 {
  region qreg : Global {
    let finder = CompModuleFinder.empty qreg;
    finder.add_prefix ("", ".");
    let session = CompQuerier.mk (qreg, finder);
    let mid: ModuleID qreg = struct {
      name = String.from_view (qreg, "bapel.core"),
      pos = Pos.empty ()
    };
    match session.query_module (&mid) {
      ok res => {
        if res.decls.size () == 0 {
          eprint [String Static] "FAIL: query module bapel.core returned no decls";
          1
        } else {
          0
        }
      },
      err e => {
        eprint [String Static] "FAIL: query module bapel.core failed:";
        eprint [String qreg] e;
        1
      }
    }
  }
}

pub fn main () -> i32 {
  let rc: i32 = 0;
  if test_query_bpl_file () != 0 {
    rc <- 1;
  };
  if test_query_header_file () != 0 {
    rc <- 1;
  };
  if test_query_module () != 0 {
    rc <- 1;
  };
  rc
}
