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

TEST(NormalizeTest, GoldenFiles) {
  auto matches = tests::glob("tests/testdata/in/*.bpl");
  ASSERT_FALSE(matches.empty());

  comp::ModuleFinder finder({}, {{"", "."}});
  comp::Querier querier(finder);

  for (const auto& inFile : matches) {
    ctx.run(inFile, [&](tests::TestContext& sub_ctx) {
      auto directives = tests::TestDirectives::parse_from_file(inFile);
      if (!directives.should_run_stage("normalize")) return;

      std::string wantFile = tests::replace_string(tests::replace_extension(inFile, ".out"), "tests/testdata/in/", "tests/testdata/normalize/");

      IrModule mod;
      std::string err;
      bool ok = comp::normalize_module(querier, inFile, mod, err);

      if (directives.expects_error("normalize")) {
        if (ok) {
          sub_ctx.add_error("expected normalize error for " + inFile + " but normalization succeeded", __FILE__, __LINE__);
          return;
        }
      } else {
        if (!ok) {
          sub_ctx.add_error("normalize failed on " + inFile + ":\n" + err, __FILE__, __LINE__);
          return;
        }
      }

      bapel::ArenaRegion tmp_reg;
      std::string got = ok ? std::string(::modules::bapel_compiler_ir::inherents::IrModule::to_bpl_string(&mod, &tmp_reg.region, true).view()) : (err + "\n");

      std::string diff_str;
      if (!tests::diff_out_regen(got, wantFile, diff_str)) {
        sub_ctx.add_error("in test " + inFile + ":\n" + diff_str, __FILE__, __LINE__);
      }
    });
  }
}
