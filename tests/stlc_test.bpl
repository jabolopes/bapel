module tests.stlc_test

imports {
  bapel.collections
  bapel.compiler.comp
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.region
  tests.test_util
}

fn test_infer_term (regen: bool, fails: &i32) -> () {
  region reg : Global {
    let err_out = Stderr.mk ();
    let matches = glob (reg, "tests/testdata/stlc/*.stlc.in");
    if matches.size () == 0 {
      format (&err_out, "FAIL: StlcTest.InferTerm found no input files\n");
      *fails <- *fails + 1;
      return ();
    };

    let finder = CompModuleFinder.empty reg;
    finder.add_prefix ("", ".");
    let querier = CompQuerier.mk (reg, finder);

    for in_file in matches {
      region tmp : Global {
        let directives = TestDirectives.parse_from_file (tmp, in_file);
        if directives.should_run_stage "infer" {
          let want_file = replace_extension (tmp, in_file, ".out");
          let opts = directives.typecheck_options;
          opts.skip_term_typechecker <- true;
          opts.skip_undefined_term_checks <- true;

          let res = comp_typecheck_module_from_file (&querier, opts, in_file);
          let expect_err = directives.expects_error "infer";
          match res {
            ok mod => {
              if expect_err {
                format (&err_out, "FAIL: expected infer error for {in_file} but inference succeeded\n");
                *fails <- *fails + 1;
              } else {
                let got = mod.to_bpl_string (tmp, true);
                match diff_out_regen (tmp, got, want_file, regen) {
                  none _ => (),
                  some diff_str => {
                    format (&err_out, "FAIL in test {in_file}:\n{diff_str}\n");
                    *fails <- *fails + 1;
                  }
                };
              };
            },
            err e => {
              if !expect_err {
                format (&err_out, "FAIL: infer failed on {in_file}:\n{e}\n");
                *fails <- *fails + 1;
              } else {
                let sb_got = StringBuilder.mk tmp;
                format (&sb_got, "{e}\n");
                let got = sb_got.freeze ();
                match diff_out_regen (tmp, got, want_file, regen) {
                  none _ => (),
                  some diff_str => {
                    format (&err_out, "FAIL in test {in_file}:\n{diff_str}\n");
                    *fails <- *fails + 1;
                  }
                };
              };
            }
          };
        };
      };
    };
  };
}

fn test_typecheck_term (fails: &i32) -> () {
  region reg : Global {
    let err_out = Stderr.mk ();
    let matches = glob (reg, "tests/testdata/stlc/*.stlc.in");
    if matches.size () == 0 {
      format (&err_out, "FAIL: StlcTest.TypecheckTerm found no input files\n");
      *fails <- *fails + 1;
      return ();
    };

    let finder = CompModuleFinder.empty reg;
    finder.add_prefix ("", ".");
    let querier = CompQuerier.mk (reg, finder);

    for in_file in matches {
      region tmp : Global {
        let directives = TestDirectives.parse_from_file (tmp, in_file);
        if directives.should_run_stage "typecheck" {
          let opts = directives.typecheck_options;
          opts.skip_term_typechecker <- false;
          opts.skip_undefined_term_checks <- true;

          let res = comp_typecheck_module_from_file (&querier, opts, in_file);
          let expect_err = directives.expects_error "typecheck";
          match res {
            ok _ => {
              if expect_err {
                format (&err_out, "FAIL: expected typecheck error for {in_file} but typechecking succeeded\n");
                *fails <- *fails + 1;
              };
            },
            err e => {
              if !expect_err {
                format (&err_out, "FAIL in test {in_file}: {e}\n");
                *fails <- *fails + 1;
              };
            }
          };
        };
      };
    };
  };
}

pub fn main () -> i32 {
  let regen = has_regen_flag ();
  let fails: i32 = 0;
  test_infer_term (regen, &fails);
  test_typecheck_term (&fails);
  if fails != 0 { 1 } else { 0 }
}
