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

tests/region_test_san: tests/region_test.cc bapel/region_runtime.h bapel/core_region.h bapel/core_string.h
	$(CXX) -O1 -g -std=c++20 -Wno-deprecated-declarations -fsanitize=address,undefined -fno-omit-frame-pointer -I. tests/region_test.cc -o $@

.PHONY: san
san: bpl tests/region_test_san
	./tests/region_test_san
	./bpl build --san tests.query_test
	./out/tests.query_test.san
	./bpl build --san tests.ir_type_test
	./out/tests.ir_type_test.san
	./bpl build --san tests.golden_tests
	./out/tests.golden_tests.san
	./bpl build --san tests.typecheck_test
	./out/tests.typecheck_test.san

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
	rm -rf out/ bpl tests/region_test tests/region_test_san

.PHONY: gen-parser
gen-parser:
	mkdir -p cpp_parser/generated
	antlr4 -Dlanguage=Cpp -visitor -no-listener -Xexact-output-dir -o cpp_parser/generated cpp_parser/bapel.g4

.PHONY: gen-parser-cpp
gen-parser-cpp: gen-parser


