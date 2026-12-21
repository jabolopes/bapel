module tests.golden_tests

imports {
  bapel.args
  bapel.collections
  bapel.compiler.ast
  bapel.compiler.codegen.cpp
  bapel.compiler.comp
  bapel.compiler.ir
  bapel.compiler.parser
  bapel.core
  bapel.format
  bapel.region
  tests.test_util
}

fn ensure_trailing_newline ['r: Region](reg: RegionHandle 'r, s: String 'r) -> String 'r {
  let n = s.size ();
  if n == 0 || s.at (n - 1) != '\n' {
    let sb = StringBuilder.mk reg;
    sb.append s;
    sb.append "\n";
    sb.freeze ()
  } else {
    s
  }
}

fn check_golden ['r: Region, 'f: Region, 'w: Region](
  reg: RegionHandle 'r,
  in_file: String 'f,
  want_file: String 'w,
  got: String 'r,
  regen: bool,
  fails: &i32
) -> () {
  match diff_out_regen (reg, got, want_file, regen) {
    none _ => (),
    some diff_str => {
      let err_out = Stderr.mk ();
      format (&err_out, "FAIL in test {in_file}:\n{diff_str}\n");
      *fails <- *fails + 1;
    }
  };
}

fn test_parser_goldens (regen: bool, fails: &i32) -> () {
  region reg : Global {
    let err_out = Stderr.mk ();
    let matches = glob (reg, "tests/testdata/in/*.bpl");
    if matches.size () == 0 {
      format (&err_out, "FAIL: ParserTest.GoldenFiles found no input files\n");
      *fails <- *fails + 1;
      return ();
    };

    for in_file in matches {
      region tmp : Global {
        let directives = TestDirectives.parse_from_file (tmp, in_file);
        if directives.should_run_stage "parse" {
          let want_file = replace_string (tmp, replace_extension (tmp, in_file, ".bpl"), "tests/testdata/in/", "tests/testdata/parser/");
          let expect_err = directives.expects_error "parse";
          match parser_ffi::parse_ast_file (tmp, in_file) {
            ok sf => {
              if expect_err {
                format (&err_out, "FAIL: expected parse error for {in_file} but parser succeeded\n");
                *fails <- *fails + 1;
              } else {
                let got = ensure_trailing_newline (tmp, sf.to_string (tmp, true));
                check_golden (tmp, in_file, want_file, got, regen, fails);
              };
            },
            err e => {
              if !expect_err {
                format (&err_out, "FAIL: parser failed on {in_file}:\n{e}\n");
                *fails <- *fails + 1;
              } else {
                let got = ensure_trailing_newline (tmp, e);
                check_golden (tmp, in_file, want_file, got, regen, fails);
              };
            }
          };
        };
      };
    };
  };
}

fn test_normalize_goldens (regen: bool, fails: &i32) -> () {
  region reg : Global {
    let err_out = Stderr.mk ();
    let matches = glob (reg, "tests/testdata/in/*.bpl");
    if matches.size () == 0 {
      format (&err_out, "FAIL: NormalizeTest.GoldenFiles found no input files\n");
      *fails <- *fails + 1;
      return ();
    };

    let finder = CompModuleFinder.empty reg;
    finder.add_prefix ("", ".");
    let querier = CompQuerier.mk (reg, finder);

    for in_file in matches {
      region tmp : Global {
        let directives = TestDirectives.parse_from_file (tmp, in_file);
        if directives.should_run_stage "normalize" {
          let want_file = replace_string (tmp, replace_extension (tmp, in_file, ".out"), "tests/testdata/in/", "tests/testdata/normalize/");
          let expect_err = directives.expects_error "normalize";
          match comp_normalize_module (&querier, in_file) {
            ok mod => {
              if expect_err {
                format (&err_out, "FAIL: expected normalize error for {in_file} but normalization succeeded\n");
                *fails <- *fails + 1;
              } else {
                let got = mod.to_bpl_string (tmp, true);
                check_golden (tmp, in_file, want_file, got, regen, fails);
              };
            },
            err e => {
              if !expect_err {
                format (&err_out, "FAIL: normalize failed on {in_file}:\n{e}\n");
                *fails <- *fails + 1;
              } else {
                let sb = StringBuilder.mk tmp;
                format (&sb, "{e}\n");
                check_golden (tmp, in_file, want_file, sb.freeze (), regen, fails);
              };
            }
          };
        };
      };
    };
  };
}

fn test_infer_goldens (regen: bool, fails: &i32) -> () {
  region reg : Global {
    let err_out = Stderr.mk ();
    let matches = glob (reg, "tests/testdata/in/*.bpl");
    if matches.size () == 0 {
      format (&err_out, "FAIL: InferTest.GoldenFiles found no input files\n");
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
          let want_file = replace_string (tmp, replace_extension (tmp, in_file, ".out"), "tests/testdata/in/", "tests/testdata/typecheck/");
          let opts = directives.typecheck_options;
          opts.skip_term_typechecker <- true;
          let expect_err = directives.expects_error "infer";
          match comp_typecheck_module_from_file (&querier, opts, in_file) {
            ok mod => {
              if expect_err {
                format (&err_out, "FAIL: expected infer error for {in_file} but inference succeeded\n");
                *fails <- *fails + 1;
              } else if !(directives.expects_error "typecheck") {
                let got = mod.to_bpl_string (tmp, true);
                check_golden (tmp, in_file, want_file, got, regen, fails);
              };
            },
            err e => {
              if !expect_err {
                format (&err_out, "FAIL: infer failed on {in_file}:\n{e}\n");
                *fails <- *fails + 1;
              } else {
                let sb = StringBuilder.mk tmp;
                format (&sb, "{e}\n");
                check_golden (tmp, in_file, want_file, sb.freeze (), regen, fails);
              };
            }
          };
        };
      };
    };
  };
}

fn test_typecheck_goldens (regen: bool, fails: &i32) -> () {
  region reg : Global {
    let err_out = Stderr.mk ();
    let matches = glob (reg, "tests/testdata/in/*.bpl");
    if matches.size () == 0 {
      format (&err_out, "FAIL: TypecheckTest.GoldenFiles found no input files\n");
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
          let want_file = replace_string (tmp, replace_extension (tmp, in_file, ".out"), "tests/testdata/in/", "tests/testdata/typecheck/");
          let opts = directives.typecheck_options;
          opts.skip_term_typechecker <- false;
          let expect_err = directives.expects_error "typecheck";
          match comp_typecheck_module_from_file (&querier, opts, in_file) {
            ok mod => {
              if expect_err {
                format (&err_out, "FAIL: expected typecheck error for {in_file} but typechecking succeeded\n");
                *fails <- *fails + 1;
              } else {
                let got = mod.to_bpl_string (tmp, true);
                check_golden (tmp, in_file, want_file, got, regen, fails);
              };
            },
            err e => {
              if !expect_err {
                format (&err_out, "FAIL: typecheck failed on {in_file}:\n{e}\n");
                *fails <- *fails + 1;
              } else {
                let sb = StringBuilder.mk tmp;
                format (&sb, "{e}\n");
                check_golden (tmp, in_file, want_file, sb.freeze (), regen, fails);
              };
            }
          };
        };
      };
    };
  };
}

fn test_cpp_codegen_goldens (regen: bool, fails: &i32) -> () {
  region reg : Global {
    let err_out = Stderr.mk ();
    let matches = glob (reg, "tests/testdata/in/*.bpl");
    if matches.size () == 0 {
      format (&err_out, "FAIL: CppPrinterTest.GoldenFiles found no input files\n");
      *fails <- *fails + 1;
      return ();
    };

    let finder = CompModuleFinder.empty reg;
    finder.add_prefix ("", ".");
    let querier = CompQuerier.mk (reg, finder);

    for in_file in matches {
      region tmp : Global {
        let directives = TestDirectives.parse_from_file (tmp, in_file);
        if directives.should_run_stage "cpp_codegen" {
          let opts = directives.typecheck_options;
          match comp_typecheck_module_from_file (&querier, opts, in_file) {
            err e => {
              format (&err_out, "FAIL: cpp_codegen typecheck failed on {in_file}:\n{e}\n");
              *fails <- *fails + 1;
            },
            ok typed => {
              let mod = record_anonymous_types_from_module (reg, &typed);
              let want_h = replace_string (tmp, replace_extension (tmp, in_file, ".h"), "tests/testdata/in/", "tests/testdata/cpp/");
              let want_cc = replace_string (tmp, replace_extension (tmp, in_file, ".cc"), "tests/testdata/in/", "tests/testdata/cpp/");
              let got_h = clang_format (tmp, want_h, print_module_to_string_in (reg, tmp, &mod, PrinterMode.mode_public_header ()));
              let got_cc = clang_format (tmp, want_cc, print_module_to_string_in (reg, tmp, &mod, PrinterMode.mode_source ()));
              check_golden (tmp, in_file, want_h, got_h, regen, fails);
              check_golden (tmp, in_file, want_cc, got_cc, regen, fails);
            }
          };
        };
      };
    };
  };
}

fn test_stlc_goldens (regen: bool, fails: &i32) -> () {
  region reg : Global {
    let err_out = Stderr.mk ();
    let matches = glob (reg, "tests/testdata/stlc/*.stlc.in");
    if matches.size () == 0 {
      format (&err_out, "FAIL: StlcTest found no input files\n");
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
          let expect_err = directives.expects_error "infer";
          match comp_typecheck_module_from_file (&querier, opts, in_file) {
            ok mod => {
              if expect_err {
                format (&err_out, "FAIL: expected stlc infer error for {in_file} but inference succeeded\n");
                *fails <- *fails + 1;
              } else {
                let got = mod.to_bpl_string (tmp, true);
                check_golden (tmp, in_file, want_file, got, regen, fails);
              };
            },
            err e => {
              if !expect_err {
                format (&err_out, "FAIL: stlc infer failed on {in_file}:\n{e}\n");
                *fails <- *fails + 1;
              } else {
                let sb = StringBuilder.mk tmp;
                format (&sb, "{e}\n");
                check_golden (tmp, in_file, want_file, sb.freeze (), regen, fails);
              };
            }
          };
        };
        if directives.should_run_stage "typecheck" {
          let opts = directives.typecheck_options;
          opts.skip_term_typechecker <- false;
          opts.skip_undefined_term_checks <- true;
          let expect_err = directives.expects_error "typecheck";
          match comp_typecheck_module_from_file (&querier, opts, in_file) {
            ok _ => {
              if expect_err {
                format (&err_out, "FAIL: expected stlc typecheck error for {in_file} but typechecking succeeded\n");
                *fails <- *fails + 1;
              };
            },
            err e => {
              if !expect_err {
                format (&err_out, "FAIL: stlc typecheck failed on {in_file}: {e}\n");
                *fails <- *fails + 1;
              };
            }
          };
        };
      };
    };
  };
}

fn stage_selected (target: String Static) -> bool {
  region tmp : Global {
    let args = get_args tmp;
    let has_filter = false;
    let n = args.size ();
    for i in Range.mk (1, n) {
      let a = args.get i;
      if a != "-regen" && a != "--regen" {
        has_filter <- true;
        if a == target {
          return true;
        };
      };
    };
    !has_filter
  }
}

pub fn main (argc: Argc, argv: Argv) -> i32 {
  init (argc, argv);
  let regen = has_regen_flag ();
  let fails: i32 = 0;
  if stage_selected "parse" {
    test_parser_goldens (regen, &fails);
  };
  if stage_selected "normalize" {
    test_normalize_goldens (regen, &fails);
  };
  if stage_selected "infer" {
    test_infer_goldens (regen, &fails);
  };
  if stage_selected "typecheck" {
    test_typecheck_goldens (regen, &fails);
  };
  if stage_selected "cpp_codegen" {
    test_cpp_codegen_goldens (regen, &fails);
  };
  if stage_selected "stlc" {
    test_stlc_goldens (regen, &fails);
  };
  if fails != 0 { 1 } else { 0 }
}
