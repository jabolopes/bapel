module tests.typecheck_test

imports {
  bapel.collections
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

fn expect_true (cond: bool, msg: String Static, fails: &i32) -> () {
  if !cond {
    let err_out = Stderr.mk ();
    format (&err_out, "FAIL: {msg}\n");
    *fails <- *fails + 1;
  };
}

fn test_multi_file_module (fails: &i32) -> () {
  region reg : Global {
    let tmp_dir = "/tmp/bapel_multi_file_test";
    create_directories tmp_dir;

    let finder = CompModuleFinder.empty reg;
    finder.add_prefix ("", ".");
    let querier = CompQuerier.mk (reg, finder);
    let opts = default_opts ();

    // 1. Equal-weight type, fn, trait, and impl blocks across base and impl files,
    //    plus per-file import scoping (impl imports bapel.core, base does not).
    let ok_base = "/tmp/bapel_multi_file_test/ok_mod.bpl";
    let ok_impl = "/tmp/bapel_multi_file_test/ok_mod_impl.bpl";
    write_file (
      ok_base,
      "module ok_mod\nimpls {\n  \"ok_mod_impl.bpl\"\n}\npub type Boxed = struct { val: i64 }\npub fn use_both(b: Boxed, s: Label) -> i64 {\n  b.get () + s.tag ()\n}\n"
    );
    write_file (
      ok_impl,
      "implements ok_mod\nimports {\n  bapel.core\n}\npub type Label = struct { id: i64 }\npub fn make_str() -> String Static { \"hi\" }\npub trait Tagged {\n  fn tag(self: Self) -> i64\n}\nimpl Boxed {\n  fn get(self: Self) -> i64 { self.val }\n}\nimpl Tagged for Label {\n  fn tag(self: Self) -> i64 { self.id }\n}\n"
    );

    match comp_typecheck_module_from_file (&querier, opts, ok_base) {
      err e => {
        let err_out = Stderr.mk ();
        format (&err_out, "FAIL: MultiFileModule #1 failed: {e}\n");
        *fails <- *fails + 1;
      },
      ok mod => {
        expect_true (mod.functions.size () == 2, "MultiFileModule #1 functions.size() == 2", fails);
        expect_true (mod.trait_impls.size () == 2, "MultiFileModule #1 trait_impls.size() == 2", fails);
      }
    };

    // 2. Per-file import scoping: base file must NOT see Vec imported only by impl file.
    let bad_base = "/tmp/bapel_multi_file_test/bad_scope.bpl";
    let bad_impl = "/tmp/bapel_multi_file_test/bad_scope_impl.bpl";
    write_file (
      bad_base,
      "module bad_scope\nimpls {\n  \"bad_scope_impl.bpl\"\n}\npub type Leak = struct { v: Vec Global i64 }\n"
    );
    write_file (
      bad_impl,
      "implements bad_scope\nimports {\n  bapel.region\n}\npub type Ok = struct { v: Vec Global i64 }\n"
    );

    match comp_typecheck_module_from_file (&querier, opts, bad_base) {
      ok _ => {
        expect_true (false, "MultiFileModule #2 expected error for Vec leak", fails);
      },
      err e => {
        expect_true (e.find ("Vec", 0) >= 0, "MultiFileModule #2 error mentions Vec", fails);
      }
    };

    // 3. Whole-module typechecking of bapel/compiler/ir.bpl (7 impl files).
    match comp_typecheck_module_from_file (&querier, opts, "bapel/compiler/ir.bpl") {
      err e => {
        let err_out = Stderr.mk ();
        format (&err_out, "FAIL: MultiFileModule #3 failed: {e}\n");
        *fails <- *fails + 1;
      },
      ok mod => {
        expect_true (mod.mod_impls.size () == 7, "MultiFileModule #3 ir.bpl mod_impls.size() == 7", fails);
      }
    };

    // 4. Imported ImplDecl export filtering: pub type impls exported, private not.
    let exp_mod = "/tmp/bapel_multi_file_test/exp_mod.bpl";
    let imp_mod = "/tmp/bapel_multi_file_test/imp_mod.bpl";
    write_file (
      exp_mod,
      "module exp_mod\npub type PubT = struct { v: i64 }\ntype PrivT = struct { v: i64 }\nimpl PubT {\n  fn val(self: Self) -> i64 { self.v }\n}\nimpl PrivT {\n  fn secret(self: Self) -> i64 { self.v }\n}\n"
    );
    write_file (
      imp_mod,
      "module imp_mod\nimports {\n  exp_mod\n}\npub fn read_pub(x: PubT) -> i64 { x.val () }\n"
    );

    let f4 = CompModuleFinder.empty reg;
    f4.add_module ("exp_mod", tmp_dir);
    f4.add_prefix ("", ".");
    let q4 = CompQuerier.mk (reg, f4);
    match comp_typecheck_module_from_file (&q4, opts, imp_mod) {
      err e => {
        let err_out = Stderr.mk ();
        format (&err_out, "FAIL: MultiFileModule #4 failed: {e}\n");
        *fails <- *fails + 1;
      },
      ok mod => {
        let printed = mod.to_bpl_string (reg, false);
        expect_true (printed.find ("impl PubT", 0) >= 0, "MultiFileModule #4 exports impl PubT", fails);
        expect_true (printed.find ("PrivT", 0) < 0, "MultiFileModule #4 hides PrivT", fails);
      }
    };

    // 5. Direct-only imports: transitive imports are rejected.
    let mod_a = "/tmp/bapel_multi_file_test/mod_a.bpl";
    let mod_b = "/tmp/bapel_multi_file_test/mod_b.bpl";
    let mod_c = "/tmp/bapel_multi_file_test/mod_c.bpl";
    write_file (mod_a, "module mod_a\npub fn a_fn() -> i64 { 1 }\n");
    write_file (mod_b, "module mod_b\nimports {\n  mod_a\n}\npub fn b_fn() -> i64 { a_fn () }\n");
    write_file (mod_c, "module mod_c\nimports {\n  mod_b\n}\npub fn c_fn() -> i64 { a_fn () }\n");

    let f5 = CompModuleFinder.empty reg;
    f5.add_module ("mod_a", tmp_dir);
    f5.add_module ("mod_b", tmp_dir);
    f5.add_prefix ("", ".");
    let q5 = CompQuerier.mk (reg, f5);
    match comp_typecheck_module_from_file (&q5, opts, mod_c) {
      ok _ => expect_true (false, "MultiFileModule #5 expected transitive import error", fails),
      err _ => ()
    };

    // 6. Shadowing: local > current module > imported module.
    let shad_imp = "/tmp/bapel_multi_file_test/shad_imp.bpl";
    let shad_cur = "/tmp/bapel_multi_file_test/shad_cur.bpl";
    write_file (shad_imp, "module shad_imp\npub fn target() -> i64 { 10 }\n");
    write_file (
      shad_cur,
      "module shad_cur\nimports {\n  shad_imp\n}\npub fn target() -> i64 { 20 }\npub fn use_cur() -> i64 { target () }\npub fn use_local(target: i64) -> i64 { target }\n"
    );

    let f6 = CompModuleFinder.empty reg;
    f6.add_module ("shad_imp", tmp_dir);
    f6.add_prefix ("", ".");
    let q6 = CompQuerier.mk (reg, f6);
    match comp_typecheck_module_from_file (&q6, opts, shad_cur) {
      err e => {
        let err_out = Stderr.mk ();
        format (&err_out, "FAIL: MultiFileModule #6 failed: {e}\n");
        *fails <- *fails + 1;
      },
      ok _ => ()
    };

    // 7. Same-name imports across sibling files in a multi-file module.
    let sib_a = "/tmp/bapel_multi_file_test/sib_a.bpl";
    let sib_b = "/tmp/bapel_multi_file_test/sib_b.bpl";
    let sib_dir = "/tmp/bapel_multi_file_test/sib_mod";
    create_directories sib_dir;
    let sib_f1 = "/tmp/bapel_multi_file_test/sib_mod/f1.bpl";
    let sib_f2 = "/tmp/bapel_multi_file_test/sib_mod/f2.bpl";
    write_file (sib_a, "module sib_a\npub fn get_val() -> i64 { 1 }\n");
    write_file (sib_b, "module sib_b\npub fn get_val() -> i64 { 2 }\n");
    write_file (sib_f1, "module sib_mod\nimports {\n  sib_a\n}\npub fn from_a() -> i64 { get_val () }\n");
    write_file (sib_f2, "module sib_mod\nimports {\n  sib_b\n}\npub fn from_b() -> i64 { get_val () }\n");

    let f7 = CompModuleFinder.empty reg;
    f7.add_module ("sib_a", tmp_dir);
    f7.add_module ("sib_b", tmp_dir);
    f7.add_prefix ("", ".");
    let q7 = CompQuerier.mk (reg, f7);
    match comp_typecheck_module_from_file (&q7, opts, sib_f1) {
      err e => {
        let err_out = Stderr.mk ();
        format (&err_out, "FAIL: MultiFileModule #7 failed: {e}\n");
        *fails <- *fails + 1;
      },
      ok _ => ()
    };
  };
}

fn test_zero_global_allocations (fails: &i32) -> () {
  region arena : Global {
    let before = global_bytes_allocated ();
    let finder = CompModuleFinder.empty arena;
    finder.add_prefix ("", ".");
    let querier = CompQuerier.mk (arena, finder);
    let opts = default_opts ();
    match comp_typecheck_module_from_file (&querier, opts, "bapel/compiler/ir.bpl") {
      err e => {
        let err_out = Stderr.mk ();
        format (&err_out, "FAIL: ZeroGlobalAllocations typecheck failed: {e}\n");
        *fails <- *fails + 1;
      },
      ok _ => {
        let after = global_bytes_allocated ();
        if after != before {
          let err_out = Stderr.mk ();
          let diff = after - before;
          format (&err_out, "FAIL: ZeroGlobalAllocations allocated {diff} bytes in Global\n");
          *fails <- *fails + 1;
        };
      }
    };
  };
}

pub fn main () -> i32 {
  let fails: i32 = 0;
  test_multi_file_module (&fails);
  test_zero_global_allocations (&fails);
  if fails != 0 { 1 } else { 0 }
}
