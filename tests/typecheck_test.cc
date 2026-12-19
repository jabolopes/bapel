#include "tests/test_util.h"
#include "tests/comp_session.h"

#include <filesystem>
#include <fstream>
#include <string>
#include <vector>

using namespace ::modules::bapel_core;
using namespace ::modules::bapel_compiler_ir;
using namespace ::modules::bapel_compiler_ast;
using namespace ::modules::bapel_compiler_ts;
using namespace ::modules::bapel_compiler_comp;
using namespace ::modules::bapel_compiler_codegen_cpp;

TEST(TypecheckTest, GoldenFiles) {
  auto matches = tests::glob("tests/testdata/in/*.bpl");
  ASSERT_FALSE(matches.empty());

  comp::ModuleFinder finder({}, {{"", "."}});
  comp::Querier querier(finder);

  for (const auto& inFile : matches) {
    ctx.run(inFile, [&](tests::TestContext& sub_ctx) {
      auto directives = tests::TestDirectives::parse_from_file(inFile);
      if (!directives.should_run_stage("typecheck")) return;

      std::string wantFile = tests::replace_string(tests::replace_extension(inFile, ".out"), "tests/testdata/in/", "tests/testdata/typecheck/");

      comp::TypecheckOptions options = directives.typecheck_options;
      options.skip_term_typechecker = false;

      IrTypedModule mod;
      std::string err;
      bool ok = comp::typecheck_module_from_file(querier, options, inFile, mod, err);

      if (directives.expects_error("typecheck")) {
        if (ok) {
          sub_ctx.add_error("expected typecheck error for " + inFile + " but typechecking succeeded", __FILE__, __LINE__);
          return;
        }
      } else {
        if (!ok) {
          sub_ctx.add_error("typecheck failed on " + inFile + ":\n" + err, __FILE__, __LINE__);
          return;
        }
      }

      bapel::ArenaRegion tmp_reg;
      std::string got = ok ? std::string(::modules::bapel_compiler_ir::inherents::IrTypedModule::to_bpl_string(&mod, &tmp_reg.region, true).view()) : (err + "\n");

      std::string diff_str;
      if (!tests::diff_out_regen(got, wantFile, diff_str)) {
        sub_ctx.add_error("in test " + inFile + ":\n" + diff_str, __FILE__, __LINE__);
      }
    });
  }
}

TEST(TypecheckTest, MultiFileModule) {
  namespace fs = std::filesystem;
  std::string tmp_dir = "/tmp/bapel_multi_file_test";
  fs::create_directories(tmp_dir);

  auto write_file = [&](const std::string& path, const std::string& content) {
    std::ofstream ofs(path);
    ofs << content;
  };

  comp::ModuleFinder finder({}, {{"", "."}});
  comp::Querier querier(finder);
  comp::TypecheckOptions options;

  // 1. Equal-weight type, fn, trait, and impl blocks across base and impl files,
  //    plus per-file import scoping (impl imports bapel.core, base does not).
  std::string ok_base = tmp_dir + "/ok_mod.bpl";
  std::string ok_impl = tmp_dir + "/ok_mod_impl.bpl";
  write_file(ok_base,
      "module ok_mod\n"
      "impls {\n"
      "  \"ok_mod_impl.bpl\"\n"
      "}\n"
      "pub type Boxed = struct { val: i64 }\n"
      "pub fn use_both(b: Boxed, s: Label) -> i64 {\n"
      "  b.get () + s.tag ()\n"
      "}\n");
  write_file(ok_impl,
      "implements ok_mod\n"
      "imports {\n"
      "  bapel.core\n"
      "}\n"
      "pub type Label = struct { id: i64 }\n"
      "pub fn make_str() -> String Static { \"hi\" }\n"
      "pub trait Tagged {\n"
      "  fn tag(self: Self) -> i64\n"
      "}\n"
      "impl Boxed {\n"
      "  fn get(self: Self) -> i64 { self.val }\n"
      "}\n"
      "impl Tagged for Label {\n"
      "  fn tag(self: Self) -> i64 { self.id }\n"
      "}\n");

  {
    IrTypedModule mod;
    std::string err;
    bool ok = comp::typecheck_module_from_file(querier, options, ok_base, mod, err);
    ASSERT_TRUE(ok);
    ASSERT_EQ(mod.functions.size(), static_cast<size_t>(2));
    ASSERT_EQ(mod.trait_impls.size(), static_cast<size_t>(2));
  }

  // 2. Per-file import scoping: base file must NOT see Vec imported only by impl file.
  std::string bad_base = tmp_dir + "/bad_scope.bpl";
  std::string bad_impl = tmp_dir + "/bad_scope_impl.bpl";
  write_file(bad_base,
      "module bad_scope\n"
      "impls {\n"
      "  \"bad_scope_impl.bpl\"\n"
      "}\n"
      "pub type Leak = struct { v: Vec Global i64 }\n");
  write_file(bad_impl,
      "implements bad_scope\n"
      "imports {\n"
      "  bapel.region\n"
      "}\n"
      "pub type Ok = struct { v: Vec Global i64 }\n");

  {
    IrTypedModule mod;
    std::string err;
    bool ok = comp::typecheck_module_from_file(querier, options, bad_base, mod, err);
    ASSERT_FALSE(ok);
    ASSERT_TRUE(err.find("Vec") != std::string::npos);
  }

  // 3. Whole-module typechecking of bapel/compiler/ir.bpl (6 files).
  {
    IrTypedModule mod;
    std::string err;
    bool ok = comp::typecheck_module_from_file(querier, options, "bapel/compiler/ir.bpl", mod, err);
    ASSERT_TRUE(ok);
    ASSERT_EQ(mod.mod_impls.size(), static_cast<size_t>(7));
  }

  // 4. Imported ImplDecl export filtering: pub type impls are exported (signatures only),
  //    private type impls are NOT exported.
  std::string exp_mod = tmp_dir + "/exp_mod.bpl";
  std::string imp_mod = tmp_dir + "/imp_mod.bpl";
  write_file(exp_mod,
      "module exp_mod\n"
      "pub type PubT = struct { v: i64 }\n"
      "type PrivT = struct { v: i64 }\n"
      "impl PubT {\n"
      "  fn val(self: Self) -> i64 { self.v }\n"
      "}\n"
      "impl PrivT {\n"
      "  fn secret(self: Self) -> i64 { self.v }\n"
      "}\n");
  write_file(imp_mod,
      "module imp_mod\n"
      "imports {\n"
      "  exp_mod\n"
      "}\n"
      "pub fn read_pub(x: PubT) -> i64 { x.val () }\n");

  {
    comp::ModuleFinder local_finder({{"exp_mod", tmp_dir}}, {{"", "."}});
    comp::Querier local_querier(local_finder);
    IrTypedModule mod;
    std::string err;
    bool ok = comp::typecheck_module_from_file(local_querier, options, imp_mod, mod, err);
    ASSERT_TRUE(ok);
    bapel::ArenaRegion tmp_reg;
    std::string printed = std::string(::modules::bapel_compiler_ir::inherents::IrTypedModule::to_bpl_string(&mod, &tmp_reg.region, false).view());
    ASSERT_TRUE(printed.find("impl PubT") != std::string::npos);
    ASSERT_TRUE(printed.find("PrivT") == std::string::npos);
  }

  // 5. Direct-only imports: transitive imports are rejected.
  std::string mod_a_file = tmp_dir + "/mod_a.bpl";
  std::string mod_b_file = tmp_dir + "/mod_b.bpl";
  std::string mod_c_file = tmp_dir + "/mod_c.bpl";
  write_file(mod_a_file,
      "module mod_a\n"
      "pub fn a_fn() -> i64 { 1 }\n");
  write_file(mod_b_file,
      "module mod_b\n"
      "imports {\n"
      "  mod_a\n"
      "}\n"
      "pub fn b_fn() -> i64 { a_fn () }\n");
  write_file(mod_c_file,
      "module mod_c\n"
      "imports {\n"
      "  mod_b\n"
      "}\n"
      "pub fn c_fn() -> i64 { a_fn () }\n");

  {
    comp::ModuleFinder local_finder({{"mod_a", tmp_dir}, {"mod_b", tmp_dir}}, {{"", "."}});
    comp::Querier local_querier(local_finder);
    IrTypedModule mod;
    std::string err;
    bool ok = comp::typecheck_module_from_file(local_querier, options, mod_c_file, mod, err);
    ASSERT_FALSE(ok);
  }

  // 6. Shadowing: local > current module > imported module.
  std::string shad_imp = tmp_dir + "/shad_imp.bpl";
  std::string shad_cur = tmp_dir + "/shad_cur.bpl";
  write_file(shad_imp,
      "module shad_imp\n"
      "pub fn target() -> i64 { 10 }\n");
  write_file(shad_cur,
      "module shad_cur\n"
      "imports {\n"
      "  shad_imp\n"
      "}\n"
      "pub fn target() -> i64 { 20 }\n"
      "pub fn use_cur() -> i64 { target () }\n"
      "pub fn use_local(target: i64) -> i64 { target }\n");

  {
    comp::ModuleFinder local_finder({{"shad_imp", tmp_dir}}, {{"", "."}});
    comp::Querier local_querier(local_finder);
    IrTypedModule mod;
    std::string err;
    bool ok = comp::typecheck_module_from_file(local_querier, options, shad_cur, mod, err);
    ASSERT_TRUE(ok);
  }

  // 7. Same-name imports across sibling files in a multi-file module.
  std::string sib_a = tmp_dir + "/sib_a.bpl";
  std::string sib_b = tmp_dir + "/sib_b.bpl";
  std::string sib_dir = tmp_dir + "/sib_mod";
  std::filesystem::create_directories(sib_dir);
  std::string sib_f1 = sib_dir + "/f1.bpl";
  std::string sib_f2 = sib_dir + "/f2.bpl";
  write_file(sib_a,
      "module sib_a\n"
      "pub fn get_val() -> i64 { 1 }\n");
  write_file(sib_b,
      "module sib_b\n"
      "pub fn get_val() -> i64 { 2 }\n");
  write_file(sib_f1,
      "module sib_mod\n"
      "imports {\n"
      "  sib_a\n"
      "}\n"
      "pub fn from_a() -> i64 { get_val () }\n");
  write_file(sib_f2,
      "module sib_mod\n"
      "imports {\n"
      "  sib_b\n"
      "}\n"
      "pub fn from_b() -> i64 { get_val () }\n");

  {
    comp::ModuleFinder local_finder({{"sib_a", tmp_dir}, {"sib_b", tmp_dir}}, {{"", "."}});
    comp::Querier local_querier(local_finder);
    IrTypedModule mod;
    std::string err;
    bool ok = comp::typecheck_module_from_file(local_querier, options, sib_f1, mod, err);
    ASSERT_TRUE(ok);
  }
}

TEST(TypecheckTest, ZeroGlobalAllocations) {
  bapel::ArenaRegion arena("test_zero_global", &bapel::global_region());
  bapel::RegionScope scope(&arena.region);
  uint64_t before = bapel::global_region().bytes_allocated();

  comp::ModuleFinder finder({}, {{"", "."}});
  comp::Querier querier(finder);
  comp::TypecheckOptions options;
  IrTypedModule mod;
  std::string err;
  bool ok = comp::typecheck_module_from_file(querier, options, "bapel/compiler/ir.bpl", mod, err);
  ASSERT_TRUE(ok);

  uint64_t after = bapel::global_region().bytes_allocated();
  ASSERT_EQ(after - before, static_cast<uint64_t>(0));
}
