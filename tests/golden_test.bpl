module tests.golden_test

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
  if diff_out_regen (reg, got, want_file, regen) is some diff_str {
    let err_out = Stderr.mk ();
    format (&err_out, "FAIL in test {in_file}:\n{diff_str}\n");
    *fails <- *fails + 1;
  };
}

fn pos_is_valid(p: &Pos) -> bool {
  !(p.filename.empty ()) && p.begin_line > 0 && p.end_line >= p.begin_line
}

fn check_ast_expr_pos ['m: Region, 'r: Region](
  reg: RegionHandle 'r,
  expr: &AstExpr 'm,
  context: String 'r,
  missing: &Vec 'r (String 'r)
) -> () {
  if !pos_is_valid (&expr.pos) {
    let sb = StringBuilder.mk reg;
    format (&sb, "{context}: AstExpr has empty pos");
    missing.push (sb.freeze ());
  }
  match expr.data {
    ast_app_term at => {
      if at.fun.is_set () { check_ast_expr_pos (reg, at.fun.as_raw (), context, missing); }
      if at.arg.is_set () { check_ast_expr_pos (reg, at.arg.as_raw (), context, missing); }
    },
    ast_app_type at => {
      if at.fun.is_set () { check_ast_expr_pos (reg, at.fun.as_raw (), context, missing); }
    },
    ast_assign a => {
      if a.ret.is_set () { check_ast_expr_pos (reg, a.ret.as_raw (), context, missing); }
      if a.arg.is_set () { check_ast_expr_pos (reg, a.arg.as_raw (), context, missing); }
    },
    ast_block exprs => {
      for e in exprs { check_ast_expr_pos (reg, &e, context, missing); }
    },
    ast_injection inj => {
      if inj.value.is_set () { check_ast_expr_pos (reg, inj.value.as_raw (), context, missing); }
    },
    ast_lambda lam => {
      if lam.body.is_set () { check_ast_expr_pos (reg, lam.body.as_raw (), context, missing); }
    },
    ast_let lt => {
      if lt.value.is_set () { check_ast_expr_pos (reg, lt.value.as_raw (), context, missing); }
    },
    ast_match m => {
      if m.expr.is_set () { check_ast_expr_pos (reg, m.expr.as_raw (), context, missing); }
      for arm in m.arms {
        if arm.body.is_set () { check_ast_expr_pos (reg, arm.body.as_raw (), context, missing); }
      }
    },
    ast_projection p => {
      if p.expr.is_set () { check_ast_expr_pos (reg, p.expr.as_raw (), context, missing); }
    },
    ast_return r => {
      if r.is_set () { check_ast_expr_pos (reg, r.as_raw (), context, missing); }
    },
    ast_struct st => {
      for lv in st.values {
        if lv.value.is_set () { check_ast_expr_pos (reg, lv.value.as_raw (), context, missing); }
      }
    },
    ast_tuple elems => {
      for e in elems { check_ast_expr_pos (reg, &e, context, missing); }
    },
    ast_type_abs ta => {
      if ta.body.is_set () { check_ast_expr_pos (reg, ta.body.as_raw (), context, missing); }
    },
    ast_for f => {
      if f.cond.is_set () { check_ast_expr_pos (reg, f.cond.as_raw (), context, missing); }
      if f.body.is_set () { check_ast_expr_pos (reg, f.body.as_raw (), context, missing); }
    },
    ast_for_in fi => {
      if fi.iter.is_set () { check_ast_expr_pos (reg, fi.iter.as_raw (), context, missing); }
      if fi.body.is_set () { check_ast_expr_pos (reg, fi.body.as_raw (), context, missing); }
    },
    ast_try t => {
      if t.is_set () { check_ast_expr_pos (reg, t.as_raw (), context, missing); }
    },
    ast_region rg => {
      if rg.body.is_set () { check_ast_expr_pos (reg, rg.body.as_raw (), context, missing); }
    },
    ast_fmt fm => {
      if fm.writer.is_set () { check_ast_expr_pos (reg, fm.writer.as_raw (), context, missing); }
      for part in fm.parts {
        if part is fmt_expr fe && fe.expr.is_set () {
          check_ast_expr_pos (reg, fe.expr.as_raw (), context, missing);
        }
      }
    },
    ast_is is_e => {
      if is_e.expr.is_set () { check_ast_expr_pos (reg, is_e.expr.as_raw (), context, missing); }
    },
    ast_cond_match arms => {
      for arm in arms {
        if arm.cond.is_set () { check_ast_expr_pos (reg, arm.cond.as_raw (), context, missing); }
        if arm.body.is_set () { check_ast_expr_pos (reg, arm.body.as_raw (), context, missing); }
      }
    },
    _ => ()
  }
}

fn check_ast_source_file_pos ['m: Region, 'r: Region, 'f: Region](
  reg: RegionHandle 'r,
  sf: &AstSourceFile 'm,
  in_file: String 'f,
  fails: &i32
) -> () {
  let missing = Vec.mk reg;
  for item in sf.body {
    match item {
      ast_decl_source d => {
        if !pos_is_valid (&d.pos) {
          let sb = StringBuilder.mk reg;
          format (&sb, "{in_file}: AstDecl has empty pos");
          missing.push (sb.freeze ());
        }
      },
      ast_fn_source f => {
        if !pos_is_valid (&f.pos) {
          let sb = StringBuilder.mk reg;
          format (&sb, "{in_file}: fn {f.id} has empty pos");
          missing.push (sb.freeze ());
        }
        let ctx = format_string (reg, "{in_file} fn {f.id}");
        check_ast_expr_pos (reg, &f.body, ctx, &missing);
      },
      ast_trait_source tr => {
        if !pos_is_valid (&tr.pos) {
          let sb = StringBuilder.mk reg;
          format (&sb, "{in_file}: trait {tr.id} has empty pos");
          missing.push (sb.freeze ());
        }
        for m in tr.methods {
          if !pos_is_valid (&m.pos) {
            let sb = StringBuilder.mk reg;
            format (&sb, "{in_file}: trait {tr.id} method {m.id} has empty pos");
            missing.push (sb.freeze ());
          }
        }
      },
      ast_impl_source im => {
        if !pos_is_valid (&im.pos) {
          let sb = StringBuilder.mk reg;
          format (&sb, "{in_file}: impl has empty pos");
          missing.push (sb.freeze ());
        }
        for m in im.methods {
          if !pos_is_valid (&m.pos) {
            let sb = StringBuilder.mk reg;
            format (&sb, "{in_file}: impl method {m.id} has empty pos");
            missing.push (sb.freeze ());
          }
          let ctx = format_string (reg, "{in_file} impl method {m.id}");
          check_ast_expr_pos (reg, &m.body, ctx, &missing);
        }
      }
    }
  }
  if missing.size () > 0 {
    let err_out = Stderr.mk ();
    format (&err_out, "FAIL: missing AST Pos in {in_file} ({missing.size ()} nodes, first: {missing.get 0})\n");
    *fails <- *fails + 1;
  }
}

fn check_ir_term_pos ['m: Region, 'r: Region](
  reg: RegionHandle 'r,
  term: &IrTerm 'm,
  context: String 'r,
  missing: &Vec 'r (String 'r)
) -> () {
  if !pos_is_valid (&term.pos) {
    let sb = StringBuilder.mk reg;
    format (&sb, "{context}: IrTerm has empty pos");
    missing.push (sb.freeze ());
  }
  match term.data {
    app_term at => {
      if at.fun.is_set () { check_ir_term_pos (reg, at.fun.as_raw (), context, missing); }
      if at.arg.is_set () { check_ir_term_pos (reg, at.arg.as_raw (), context, missing); }
    },
    app_type at => {
      if at.fun.is_set () { check_ir_term_pos (reg, at.fun.as_raw (), context, missing); }
    },
    assign a => {
      if a.ret.is_set () { check_ir_term_pos (reg, a.ret.as_raw (), context, missing); }
      if a.arg.is_set () { check_ir_term_pos (reg, a.arg.as_raw (), context, missing); }
    },
    block terms => {
      for t in terms { check_ir_term_pos (reg, &t, context, missing); }
    },
    injection inj => {
      if inj.value.is_set () { check_ir_term_pos (reg, inj.value.as_raw (), context, missing); }
    },
    lambda lam => {
      if lam.body.is_set () { check_ir_term_pos (reg, lam.body.as_raw (), context, missing); }
    },
    let_t lt => {
      if lt.value.is_set () { check_ir_term_pos (reg, lt.value.as_raw (), context, missing); }
    },
    match_t m => {
      if m.term.is_set () { check_ir_term_pos (reg, m.term.as_raw (), context, missing); }
      for arm in m.arms {
        if arm.body.is_set () { check_ir_term_pos (reg, arm.body.as_raw (), context, missing); }
      }
    },
    projection p => {
      if p.term.is_set () { check_ir_term_pos (reg, p.term.as_raw (), context, missing); }
    },
    return_t r => {
      if r.is_set () { check_ir_term_pos (reg, r.as_raw (), context, missing); }
    },
    struct_t st => {
      for lv in st.values {
        if lv.value.is_set () { check_ir_term_pos (reg, lv.value.as_raw (), context, missing); }
      }
    },
    tuple_t elems => {
      for e in elems { check_ir_term_pos (reg, &e, context, missing); }
    },
    type_abs ta => {
      if ta.body.is_set () { check_ir_term_pos (reg, ta.body.as_raw (), context, missing); }
    },
    loop_t lp => {
      if lp.is_set () { check_ir_term_pos (reg, lp.as_raw (), context, missing); }
    },
    region_t rg => {
      if rg.body.is_set () { check_ir_term_pos (reg, rg.body.as_raw (), context, missing); }
    },
    _ => ()
  }
}

fn check_ir_module_pos ['m: Region, 'r: Region, 'f: Region](
  reg: RegionHandle 'r,
  stage: String Static,
  decls: &Vec 'm (IrDecl 'm),
  trait_impls: &Vec 'm (IrTraitImpl 'm),
  functions: &Vec 'm (IrFunction 'm),
  in_file: String 'f,
  fails: &i32
) -> () {
  let missing = Vec.mk reg;
  for d in decls {
    if !pos_is_valid (&d.pos) {
      let sb = StringBuilder.mk reg;
      format (&sb, "{stage} {in_file}: IrDecl has empty pos");
      missing.push (sb.freeze ());
    }
  }
  for ti in trait_impls {
    if !pos_is_valid (&ti.pos) {
      let sb = StringBuilder.mk reg;
      format (&sb, "{stage} {in_file}: IrTraitImpl has empty pos");
      missing.push (sb.freeze ());
    }
    for m in ti.methods {
      if !pos_is_valid (&m.pos) {
        let sb = StringBuilder.mk reg;
        format (&sb, "{stage} {in_file}: impl method {m.id} has empty pos");
        missing.push (sb.freeze ());
      }
      let ctx = format_string (reg, "{stage} {in_file} impl method {m.id}");
      check_ir_term_pos (reg, &m.body, ctx, &missing);
    }
  }
  for f in functions {
    if !pos_is_valid (&f.pos) {
      let sb = StringBuilder.mk reg;
      format (&sb, "{stage} {in_file}: fn {f.id} has empty pos");
      missing.push (sb.freeze ());
    }
    let ctx = format_string (reg, "{stage} {in_file} fn {f.id}");
    check_ir_term_pos (reg, &f.body, ctx, &missing);
  }
  if missing.size () > 0 {
    let err_out = Stderr.mk ();
    format (&err_out, "FAIL: missing IR Pos in {stage} {in_file} ({missing.size ()} nodes, first: {missing.get 0})\n");
    *fails <- *fails + 1;
  }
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
          let want_file = replace_string (tmp, replace_extension (tmp, in_file, ".out"), "tests/testdata/in/", "tests/testdata/parser/");
          let expect_err = directives.expects_error "parse";
          match parser_ffi::parse_ast_file (tmp, in_file) {
            ok sf => {
              if expect_err {
                format (&err_out, "FAIL: expected parse error for {in_file} but parser succeeded\n");
                *fails <- *fails + 1;
              } else {
                check_ast_source_file_pos (tmp, &sf, in_file, fails);
                let got = ensure_trailing_newline (tmp, sf.format_ast tmp);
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
                check_ir_module_pos (tmp, "normalize", &mod.decls, &mod.trait_impls, &mod.functions, in_file, fails);
                let got = mod.to_bpl_string (tmp, false);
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
                let got = mod.to_bpl_string (tmp, false);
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
                check_ir_module_pos (tmp, "normalize", &mod.decls, &mod.trait_impls, &mod.functions, in_file, fails);
                let got = mod.to_bpl_string (tmp, false);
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
              let mod = typed;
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
                check_ir_module_pos (tmp, "normalize", &mod.decls, &mod.trait_impls, &mod.functions, in_file, fails);
                let got = mod.to_bpl_string (tmp, false);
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
          let res = comp_typecheck_module_from_file (&querier, opts, in_file);
          match {
            res is ok _ && expect_err => {
              format (&err_out, "FAIL: expected stlc typecheck error for {in_file} but typechecking succeeded\n");
              *fails <- *fails + 1;
            },
            res is err e && !expect_err => {
              format (&err_out, "FAIL: stlc typecheck failed on {in_file}: {e}\n");
              *fails <- *fails + 1;
            },
            _ => ()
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
