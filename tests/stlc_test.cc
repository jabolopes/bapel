#include "tests/test_util.h"
#include "tests/comp_session.h"

#include <string>
#include <vector>

using namespace ::modules::bapel_core;
using namespace ::modules::bapel_compiler_ir;
using namespace ::modules::bapel_compiler_ast;
using namespace ::modules::bapel_compiler_ts;
using namespace ::modules::bapel_compiler_comp;
using namespace ::modules::bapel_compiler_codegen_cpp;

TEST(StlcTest, InferTerm) {
  auto matches = tests::glob("tests/testdata/stlc/*.stlc.in");
  ASSERT_FALSE(matches.empty());

  comp::ModuleFinder finder({}, {{"", "."}});
  comp::Querier querier(finder);

  for (const auto& inFile : matches) {
    ctx.run(inFile, [&](tests::TestContext& sub_ctx) {
      auto directives = tests::TestDirectives::parse_from_file(inFile);
      if (!directives.should_run_stage("infer")) return;

      std::string wantFile = tests::replace_extension(inFile, ".out");

      comp::TypecheckOptions options = directives.typecheck_options;
      options.skip_term_typechecker = true;
      options.skip_undefined_term_checks = true;

      IrTypedModule mod;
      std::string err;
      bool ok = comp::typecheck_module_from_file(querier, options, inFile, mod, err);

      if (directives.expects_error("infer")) {
        if (ok) {
          sub_ctx.add_error("expected infer error for " + inFile + " but inference succeeded", __FILE__, __LINE__);
          return;
        }
      } else {
        if (!ok) {
          sub_ctx.add_error("infer failed on " + inFile + ":\n" + err, __FILE__, __LINE__);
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

TEST(StlcTest, TypecheckTerm) {
  auto matches = tests::glob("tests/testdata/stlc/*.stlc.in");
  ASSERT_FALSE(matches.empty());

  comp::ModuleFinder finder({}, {{"", "."}});
  comp::Querier querier(finder);

  for (const auto& inFile : matches) {
    ctx.run(inFile, [&](tests::TestContext& sub_ctx) {
      auto directives = tests::TestDirectives::parse_from_file(inFile);
      if (!directives.should_run_stage("typecheck")) return;

      comp::TypecheckOptions options = directives.typecheck_options;
      options.skip_term_typechecker = false;
      options.skip_undefined_term_checks = true;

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
          sub_ctx.add_error("in test " + inFile + ": " + err, __FILE__, __LINE__);
        }
      }
    });
  }
}
