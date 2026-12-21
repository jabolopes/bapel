CXX = clang++
CXXFLAGS = -O1 -std=c++20 -Wno-deprecated-declarations $(PARSER_INCLUDES)
TEST_OBJ_DIR = tests/.obj
TEST_SRCS = tests/test_main.cc $(wildcard tests/*_test.cc)
PARSER_GEN_SRCS = cpp_parser/generated/bapelLexer.cpp cpp_parser/generated/bapelParser.cpp cpp_parser/generated/bapelBaseVisitor.cpp
PARSER_INCLUDES = -I. -Iout -Icpp_parser -Icpp_parser/generated -I/usr/include/antlr4-runtime

TEST_OBJS = $(patsubst tests/%.cc,$(TEST_OBJ_DIR)/%.o,$(TEST_SRCS))
PARSER_OBJS = $(patsubst cpp_parser/generated/%.cpp,$(TEST_OBJ_DIR)/%.o,$(PARSER_GEN_SRCS))
BAPEL_GEN_OBJS = $(TEST_OBJ_DIR)/bapel_core.o $(TEST_OBJ_DIR)/bapel_format.o $(TEST_OBJ_DIR)/bapel_collections.o $(TEST_OBJ_DIR)/bapel_ir.o $(TEST_OBJ_DIR)/bapel_ast.o $(TEST_OBJ_DIR)/bapel_codegen_cpp.o $(TEST_OBJ_DIR)/bapel_ts.o $(TEST_OBJ_DIR)/bapel_normalize.o $(TEST_OBJ_DIR)/bapel_comp.o
ALL_TEST_OBJS = $(TEST_OBJS) $(PARSER_OBJS) $(BAPEL_GEN_OBJS)
DEPS = $(ALL_TEST_OBJS:.o=.d)

.DEFAULT_GOAL := all

-include $(DEPS)

.PHONY: all
all: bpl

$(TEST_OBJ_DIR):
	mkdir -p $(TEST_OBJ_DIR)

$(TEST_OBJ_DIR)/%.o: tests/%.cc | $(TEST_OBJ_DIR)
	$(CXX) $(CXXFLAGS) -MMD -MP -c $< -o $@

$(TEST_OBJ_DIR)/%.o: cpp_parser/generated/%.cpp | $(TEST_OBJ_DIR)
	$(CXX) $(CXXFLAGS) -MMD -MP -c $< -o $@

$(TEST_OBJ_DIR)/bapel_core.o: out/bapel/core.cc | $(TEST_OBJ_DIR)
	$(CXX) $(CXXFLAGS) -MMD -MP -c $< -o $@

$(TEST_OBJ_DIR)/bapel_format.o: out/bapel/format.cc | $(TEST_OBJ_DIR)
	$(CXX) $(CXXFLAGS) -MMD -MP -c $< -o $@

$(TEST_OBJ_DIR)/bapel_collections.o: out/bapel/collections.cc | $(TEST_OBJ_DIR)
	$(CXX) $(CXXFLAGS) -MMD -MP -c $< -o $@

$(TEST_OBJ_DIR)/bapel_ir.o: out/bapel/compiler/ir.cc | $(TEST_OBJ_DIR)
	$(CXX) $(CXXFLAGS) -MMD -MP -c $< -o $@

$(TEST_OBJ_DIR)/bapel_ast.o: out/bapel/compiler/ast.cc | $(TEST_OBJ_DIR)
	$(CXX) $(CXXFLAGS) -MMD -MP -c $< -o $@

$(TEST_OBJ_DIR)/bapel_codegen_cpp.o: out/bapel/compiler/codegen/cpp.cc | $(TEST_OBJ_DIR)
	$(CXX) $(CXXFLAGS) -MMD -MP -c $< -o $@

$(TEST_OBJ_DIR)/bapel_ts.o: out/bapel/compiler/ts.cc | $(TEST_OBJ_DIR)
	$(CXX) $(CXXFLAGS) -MMD -MP -c $< -o $@

$(TEST_OBJ_DIR)/bapel_normalize.o: out/bapel/compiler/normalize.cc | $(TEST_OBJ_DIR)
	$(CXX) $(CXXFLAGS) -c $< -o $@

$(TEST_OBJ_DIR)/bapel_comp.o: out/bapel/compiler/comp.cc | $(TEST_OBJ_DIR)
	$(CXX) $(CXXFLAGS) -MMD -MP -c $< -o $@

tests/test_runner: $(ALL_TEST_OBJS)
	$(CXX) $(ALL_TEST_OBJS) -lantlr4-runtime -o $@

.PHONY: test
test: bpl
	$(MAKE) -j$$(nproc) tests/test_runner
	./tests/test_runner
	./bpl build tests.query_test
	./out/tests.query_test
	./bpl build tests.ir_type_test
	./out/tests.ir_type_test
	./bpl build tests.stlc_test
	./out/tests.stlc_test
	./bpl build tests.golden_tests
	./out/tests.golden_tests
	./bpl build tests.typecheck_test
	./out/tests.typecheck_test
	./bpl build tests.cpp_printer_test
	./out/tests.cpp_printer_test

.PHONY: bench
bench:
	python3 tests/perf/bench.py

.PHONY: san
san: bpl
	$(MAKE) -j$$(nproc) TEST_OBJ_DIR=tests/.obj-san CXXFLAGS="-O1 -g -std=c++20 -Wno-deprecated-declarations -fsanitize=address,undefined -fno-omit-frame-pointer \$$(PARSER_INCLUDES)" LDFLAGS="-fsanitize=address,undefined" tests/test_runner_san
	./tests/test_runner_san

tests/test_runner_san: $(ALL_TEST_OBJS)
	$(CXX) $(LDFLAGS) $(ALL_TEST_OBJS) -lantlr4-runtime -o $@

.PHONY: regen
regen: bpl
	rm -f tests/testdata/parser/* tests/testdata/normalize/* tests/testdata/typecheck/* tests/testdata/cpp/* tests/testdata/stlc/*.out
	./bpl build tests.stlc_test
	./out/tests.stlc_test -regen
	./bpl build tests.golden_tests
	./out/tests.golden_tests -regen

.PHONY: bpl
bpl: bootstrap/bpl
	./bootstrap/bpl build bin.main
	rm -f $@
	cp out/bin.main $@

.PHONY: bootstrap
bootstrap: bpl
	rm -f out/bpl.stage1 out/bpl.stage2
	cp bpl out/bpl.stage1
	./out/bpl.stage1 build bin.main
	cp out/bin.main out/bpl.stage2
	./out/bpl.stage2 build bin.main
	cmp out/bpl.stage2 out/bin.main
	rm -f bpl out/bpl.stage1 out/bpl.stage2
	cp out/bin.main bpl
	$(MAKE) bench
	cp bpl bootstrap/bpl

.PHONY: clean
clean:
	rm -rf out/ bpl tests/test_runner tests/test_runner_san $(TEST_OBJ_DIR) tests/.obj-san

.PHONY: gen-parser
gen-parser:
	mkdir -p cpp_parser/generated
	antlr4 -Dlanguage=Cpp -visitor -no-listener -Xexact-output-dir -o cpp_parser/generated cpp_parser/bapel.g4

.PHONY: gen-parser-cpp
gen-parser-cpp: gen-parser


