CXX = clang++
CXXFLAGS = -O1 -std=c++20 -Wno-deprecated-declarations -I.

.DEFAULT_GOAL := all

.PHONY: all
all: bpl

tests/region_test: tests/region_test.cc bapel/region_runtime.h bapel/core_region.h bapel/core_string.h
	$(CXX) $(CXXFLAGS) tests/region_test.cc -o $@

.PHONY: test
test: bpl tests/region_test
	./tests/region_test
	./bpl test tests.query_test tests.ir_type_test tests.golden_tests tests.typecheck_test tests.cpp_printer_test tests.thread_test

.PHONY: bench
bench: bpl
	./bpl test tests.bench_test

tests/region_test_san: tests/region_test.cc bapel/region_runtime.h bapel/core_region.h bapel/core_string.h
	$(CXX) -O1 -g -std=c++20 -Wno-deprecated-declarations -fsanitize=address,undefined -fno-omit-frame-pointer -I. tests/region_test.cc -o $@

.PHONY: san
san: bpl tests/region_test_san
	./tests/region_test_san
	./bpl test --san tests.query_test tests.ir_type_test tests.golden_tests tests.typecheck_test tests.thread_test

.PHONY: regen
regen: bpl
	rm -f tests/testdata/parser/* tests/testdata/normalize/* tests/testdata/typecheck/* tests/testdata/cpp/* tests/testdata/stlc/*.out
	./bpl test tests.golden_tests -- -regen

.PHONY: bpl
bpl: bootstrap/bpl
	./bootstrap/bpl build bin.main
	rm -f $@
	cp out/bin.main $@

.PHONY: bootstrap
bootstrap: bpl
	./bpl test tests.bootstrap_test
	rm -f bpl
	cp out/bin.main bpl
	$(MAKE) bench
	cp bpl bootstrap/bpl

.PHONY: clean
clean:
	rm -rf out/ bpl tests/region_test tests/region_test_san

.PHONY: gen-parser
gen-parser:
	mkdir -p cpp_parser/generated
	antlr4 -Dlanguage=Cpp -visitor -no-listener -Xexact-output-dir -o cpp_parser/generated cpp_parser/bapel.g4

.PHONY: gen-parser-cpp
gen-parser-cpp: gen-parser


