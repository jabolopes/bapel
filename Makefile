CXX = clang++
CXXFLAGS = -O1 -std=c++20 -Wno-deprecated-declarations -I.
TEST_OBJ_DIR = tests/.obj
TEST_SRCS = tests/test_main.cc $(wildcard tests/*_test.cc)

TEST_OBJS = $(patsubst tests/%.cc,$(TEST_OBJ_DIR)/%.o,$(TEST_SRCS))
DEPS = $(TEST_OBJS:.o=.d)

.DEFAULT_GOAL := all

-include $(DEPS)

.PHONY: all
all: bpl

$(TEST_OBJ_DIR):
	mkdir -p $(TEST_OBJ_DIR)

$(TEST_OBJ_DIR)/%.o: tests/%.cc | $(TEST_OBJ_DIR)
	$(CXX) $(CXXFLAGS) -MMD -MP -c $< -o $@

tests/test_runner: $(TEST_OBJS)
	$(CXX) $(TEST_OBJS) -o $@

.PHONY: test
test: bpl
	$(MAKE) -j$$(nproc) tests/test_runner
	./tests/test_runner
	./bpl build tests.query_test
	./out/tests.query_test
	./bpl build tests.ir_type_test
	./out/tests.ir_type_test
	./bpl build tests.golden_tests
	./out/tests.golden_tests
	./bpl build tests.typecheck_test
	./out/tests.typecheck_test
	./bpl build tests.cpp_printer_test
	./out/tests.cpp_printer_test

.PHONY: bench
bench: bpl
	./bpl build tests.bench_test
	./out/tests.bench_test

.PHONY: san
san: bpl
	$(MAKE) -j$$(nproc) TEST_OBJ_DIR=tests/.obj-san CXXFLAGS="-O1 -g -std=c++20 -Wno-deprecated-declarations -fsanitize=address,undefined -fno-omit-frame-pointer -I." LDFLAGS="-fsanitize=address,undefined" tests/test_runner_san
	./tests/test_runner_san
	./bpl build --san tests.query_test
	./out/tests.query_test.san
	./bpl build --san tests.ir_type_test
	./out/tests.ir_type_test.san
	./bpl build --san tests.golden_tests
	./out/tests.golden_tests.san
	./bpl build --san tests.typecheck_test
	./out/tests.typecheck_test.san

tests/test_runner_san: $(TEST_OBJS)
	$(CXX) $(LDFLAGS) $(TEST_OBJS) -o $@

.PHONY: regen
regen: bpl
	rm -f tests/testdata/parser/* tests/testdata/normalize/* tests/testdata/typecheck/* tests/testdata/cpp/* tests/testdata/stlc/*.out
	./bpl build tests.golden_tests
	./out/tests.golden_tests -regen

.PHONY: bpl
bpl: bootstrap/bpl
	./bootstrap/bpl build bin.main
	rm -f $@
	cp out/bin.main $@

.PHONY: bootstrap
bootstrap: bpl
	./bpl build tests.bootstrap_test
	./out/tests.bootstrap_test
	rm -f bpl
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


