module tests.cpp_printer_test

imports {
  bapel.collections
  bapel.compiler.codegen.cpp
  bapel.compiler.comp
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.fs
  bapel.region
  tests.test_util
}

fn default_opts () -> TypecheckOptions {
  struct {
    skip_default_context = false,
    skip_term_typechecker = false,
    skip_undefined_term_checks = false
  }
}

fn compile_to_files ['s: Region, 'f: Region, 'b: Region](
  reg: RegionHandle 's,
  querier: &CompQuerier 's,
  in_file: String 'f,
  out_base: String 'b,
  fails: &i32
) -> bool {
  let err_out = Stderr.mk ();
  match comp_typecheck_module_from_file (querier, default_opts (), in_file) {
    err e => {
      format (&err_out, "FAIL: typecheck failed for {in_file}: {e}\n");
      *fails <- *fails + 1;
      false
    },
    ok typed => {
      let mod = record_anonymous_types_from_module (reg, &typed);
      region tmp : Global {
        let h_sb = StringBuilder.mk tmp;
        format (&h_sb, "{out_base}.h");
        let h_content = print_module_to_string_in (reg, tmp, &mod, PrinterMode.mode_public_header ());
        if !(write_file (h_sb.freeze (), h_content)) {
          format (&err_out, "FAIL: failed to write {out_base}.h\n");
          *fails <- *fails + 1;
          return false;
        };

        let cc_sb = StringBuilder.mk tmp;
        format (&cc_sb, "{out_base}.cc");
        let cc_content = print_module_to_string_in (reg, tmp, &mod, PrinterMode.mode_source ());
        if !(write_file (cc_sb.freeze (), cc_content)) {
          format (&err_out, "FAIL: failed to write {out_base}.cc\n");
          *fails <- *fails + 1;
          return false;
        };
      };
      true
    }
  }
}

fn test_is_valid_cpp (fails: &i32) -> () {
  region reg : Global {
    let err_out = Stderr.mk ();
    let matches = glob (reg, "tests/testdata/cpp/*.cc");
    if matches.size () == 0 {
      format (&err_out, "FAIL: CppPrinterTest.IsValidCpp found no .cc files\n");
      *fails <- *fails + 1;
      return ();
    };

    for cc_file in matches {
      region tmp : Global {
        let in_file = replace_string (tmp, replace_extension (tmp, cc_file, ".bpl"), "tests/testdata/cpp/", "tests/testdata/in/");
        let directives = TestDirectives.parse_from_file (tmp, in_file);
        if directives.should_run_stage "cpp_compile" {
          let in_dir = parent_path (tmp, cc_file);
          let cmd_sb = StringBuilder.mk tmp;
          format (&cmd_sb, "clang++ -std=c++20 -fsyntax-only {cc_file} -I{in_dir} -I. -Iout");
          let res = run_cmd (tmp, cmd_sb.freeze ());
          if res.0 != 0 {
            let out = res.1;
            format (&err_out, "FAIL: clang++ syntax check failed for {cc_file}:\n{out}\n");
            *fails <- *fails + 1;
          };
        };
      };
    };
  };
}

fn test_cross_module_variant_anon_struct (fails: &i32) -> () {
  region reg : Global {
    let err_out = Stderr.mk ();
    let tmp_dir = "/tmp/bapel_cross_mod_variant";
    create_directories tmp_dir;

    let mod_a = "/tmp/bapel_cross_mod_variant/mod_a.bpl";
    let mod_b = "/tmp/bapel_cross_mod_variant/mod_b.bpl";

    write_file (
      mod_a,
      "module mod_a\npub type Expr = variant {\n  lit i64,\n  add struct { lhs: i64, rhs: i64 }\n}\npub type Boxed ['a] = variant {\n  empty (),\n  pair struct { first: 'a, second: 'a }\n}\n"
    );
    write_file (
      mod_b,
      "module mod_b\nimports {\n  mod_a\n}\npub fn make_add(a: i64, b: i64) -> Expr {\n  variant { Expr add = struct { lhs = a, rhs = b } }\n}\npub fn make_pair ['a](x: 'a, y: 'a) -> Boxed 'a {\n  variant { (Boxed 'a) pair = struct { first = x, second = y } }\n}\npub fn use_pair() -> Boxed i64 {\n  make_pair [i64] (1, 2)\n}\n"
    );

    let finder = CompModuleFinder.empty reg;
    finder.add_module ("mod_a", tmp_dir);
    finder.add_module ("mod_b", tmp_dir);
    finder.add_prefix ("", ".");
    let querier = CompQuerier.mk (reg, finder);

    if !(compile_to_files (reg, &querier, mod_a, "/tmp/bapel_cross_mod_variant/mod_a", fails)) {
      return ();
    };
    if !(compile_to_files (reg, &querier, mod_b, "/tmp/bapel_cross_mod_variant/mod_b", fails)) {
      return ();
    };

    let res = run_cmd (reg, "clang++ -std=c++20 -fsyntax-only /tmp/bapel_cross_mod_variant/mod_b.cc -I/tmp/bapel_cross_mod_variant -I. -Iout");
    if res.0 != 0 {
      let out = res.1;
      format (&err_out, "FAIL: clang++ failed for mod_b.cc:\n{out}\n");
      *fails <- *fails + 1;
    };
  };
}

pub fn main () -> i32 {
  let fails: i32 = 0;
  test_is_valid_cpp (&fails);
  test_cross_module_variant_anon_struct (&fails);
  if fails != 0 { 1 } else { 0 }
}
