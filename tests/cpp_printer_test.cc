#include "tests/test_util.h"
#include "tests/comp_session.h"

#include <chrono>
#include <cstdlib>
#include <filesystem>
#include <string>
#include <vector>

using namespace ::modules::bapel_core;
using namespace ::modules::bapel_compiler_ir;
using namespace ::modules::bapel_compiler_ast;
using namespace ::modules::bapel_compiler_ts;
using namespace ::modules::bapel_compiler_comp;
using namespace ::modules::bapel_compiler_codegen_cpp;

namespace stdfs = std::filesystem;

TEST(CppPrinterTest, GoldenFiles) {
  auto matches = tests::glob("tests/testdata/in/*.bpl");
  ASSERT_FALSE(matches.empty());

  comp::Session session;

  for (const auto& inFile : matches) {
    auto directives = tests::TestDirectives::parse_from_file(inFile);
    if (!directives.should_run_stage("cpp_codegen")) {
      continue;
    }

    ctx.run(inFile, [&](tests::TestContext& sub_ctx) {
      std::error_code ec;
      stdfs::path temp_dir = stdfs::temp_directory_path() / ("bapel_test_codegen_" + std::to_string(std::rand()) + "_" + std::to_string(std::chrono::system_clock::now().time_since_epoch().count()));
      stdfs::create_directories(temp_dir, ec);
      if (ec) {
        sub_ctx.add_error("Failed to create temporary directory: " + ec.message(), __FILE__, __LINE__);
        return;
      }

      std::string baseName = tests::trim_extension(tests::path_base(inFile));
      std::string gotFilenameBase = (temp_dir / baseName).string();

      int status = codegen::compile_module(&session, inFile, gotFilenameBase);
      if (status != 0) {
        sub_ctx.add_error("codegen::compile_module failed for " + inFile, __FILE__, __LINE__);
        stdfs::remove_all(temp_dir, ec);
        return;
      }

      std::string wantFileH = tests::replace_string(tests::replace_extension(inFile, ".h"), "tests/testdata/in/", "tests/testdata/cpp/");
      std::string wantFilePrivH = tests::replace_string(tests::replace_extension(inFile, "_private.h"), "tests/testdata/in/", "tests/testdata/cpp/");
      std::string wantFileCc = tests::replace_string(tests::replace_extension(inFile, ".cc"), "tests/testdata/in/", "tests/testdata/cpp/");

      std::string diff_str;
      if (!tests::diff_out_regen_file(gotFilenameBase + ".h", wantFileH, diff_str)) {
        sub_ctx.add_error(".h diff in " + inFile + ":\n" + diff_str, __FILE__, __LINE__);
      }

      if (!tests::diff_out_regen_file(gotFilenameBase + "_private.h", wantFilePrivH, diff_str)) {
        sub_ctx.add_error("_private.h diff in " + inFile + ":\n" + diff_str, __FILE__, __LINE__);
      }

      if (!tests::diff_out_regen_file(gotFilenameBase + ".cc", wantFileCc, diff_str)) {
        sub_ctx.add_error(".cc diff in " + inFile + ":\n" + diff_str, __FILE__, __LINE__);
      }

      stdfs::remove_all(temp_dir, ec);
    });
  }
}

TEST(CppPrinterTest, IsValidCpp) {
  auto matches = tests::glob("tests/testdata/cpp/*.cc");
  ASSERT_FALSE(matches.empty());

  comp::Session session;

  for (const auto& inFile : matches) {
    std::string in_file = tests::replace_string(tests::replace_extension(inFile, ".bpl"), "tests/testdata/cpp/", "tests/testdata/in/");
    auto directives = tests::TestDirectives::parse_from_file(in_file);
    if (!directives.should_run_stage("cpp_compile")) {
      continue;
    }

    ctx.run(inFile, [&](tests::TestContext& sub_ctx) {
      std::string inDir = tests::path_dir(inFile);
      std::string cmd = "clang++ -std=c++20 -fsyntax-only " + inFile + " -I" + inDir + " -I. -Iout 2>&1";

      FILE* fp = popen(cmd.c_str(), "r");
      if (!fp) {
        sub_ctx.add_error("Failed to execute clang++ for " + inFile, __FILE__, __LINE__);
        return;
      }

      char buf[1024];
      std::string output;
      while (fgets(buf, sizeof(buf), fp) != nullptr) {
        output += buf;
      }
      int ret = pclose(fp);

      if (ret != 0) {
        sub_ctx.add_error("clang++ syntax check failed for " + inFile + ":\n" + output, __FILE__, __LINE__);
      }
    });
  }
}

TEST(CppPrinterTest, CrossModuleVariantAnonStruct) {
  std::string tmp_dir = "/tmp/bapel_cross_mod_variant";
  std::filesystem::create_directories(tmp_dir);

  std::string mod_a = tmp_dir + "/mod_a.bpl";
  std::string mod_b = tmp_dir + "/mod_b.bpl";

  tests::write_file(mod_a,
      "module mod_a\n"
      "pub type Expr = variant {\n"
      "  lit i64,\n"
      "  add struct { lhs: i64, rhs: i64 }\n"
      "}\n"
      "pub type Boxed ['a] = variant {\n"
      "  empty (),\n"
      "  pair struct { first: 'a, second: 'a }\n"
      "}\n");

  tests::write_file(mod_b,
      "module mod_b\n"
      "imports {\n"
      "  mod_a\n"
      "}\n"
      "pub fn make_add(a: i64, b: i64) -> Expr {\n"
      "  variant { Expr add = struct { lhs = a, rhs = b } }\n"
      "}\n"
      "pub fn make_pair ['a](x: 'a, y: 'a) -> Boxed 'a {\n"
      "  variant { (Boxed 'a) pair = struct { first = x, second = y } }\n"
      "}\n"
      "pub fn use_pair() -> Boxed i64 {\n"
      "  make_pair [i64] (1, 2)\n"
      "}\n");

  comp::ModuleFinder finder({{"mod_a", tmp_dir}, {"mod_b", tmp_dir}}, {{"", "."}});
  comp::Session session{comp::Querier{finder}};

  ASSERT_EQ(codegen::compile_module(&session, mod_a, tmp_dir + "/mod_a"), 0);
  ASSERT_EQ(codegen::compile_module(&session, mod_b, tmp_dir + "/mod_b"), 0);

  std::string cmd = "clang++ -std=c++20 -fsyntax-only " + tmp_dir + "/mod_b.cc -I" + tmp_dir + " -I. -Iout 2>&1";
  FILE* fp = popen(cmd.c_str(), "r");
  ASSERT_TRUE(fp != nullptr);
  char buf[1024];
  std::string output;
  while (fgets(buf, sizeof(buf), fp) != nullptr) {
    output += buf;
  }
  int ret = pclose(fp);
  if (ret != 0) {
    ctx.add_error("clang++ failed for mod_b.cc:\n" + output, __FILE__, __LINE__);
  }
}
