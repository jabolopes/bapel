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
	bazel test //:grpc_grpc_test //:tests_golden_test //:tests_ir_type_test //:tests_query_test //:tests_thread_test //:tests_typecheck_test

tests/region_test_san: tests/region_test.cc bapel/region_runtime.h bapel/core_region.h bapel/core_string.h
	$(CXX) -O1 -g -std=c++20 -Wno-deprecated-declarations -fsanitize=address,undefined -fno-omit-frame-pointer -I. tests/region_test.cc -o $@

.PHONY: san
san: bpl tests/region_test_san
	./tests/region_test_san
	bazel test --config=san //:grpc_grpc_test //:tests_golden_test //:tests_ir_type_test //:tests_query_test //:tests_thread_test //:tests_typecheck_test

.PHONY: gen
gen: bpl
	./bpl gen --exclude tests/testdata --test-data "bapel/**/*.bpl" --test-data "tests/testdata/**"

.PHONY: regen
regen:
	rm -f tests/testdata/parser/* tests/testdata/normalize/* tests/testdata/typecheck/* tests/testdata/cpp/* tests/testdata/stlc/*.out
	bazel build //:tests_golden_test
	./bazel-bin/tests_golden_test -regen

.PHONY: bpl
bpl:
	bazel build //:bin_main
	rm -f $@
	cp bazel-bin/bin_main $@
	chmod +w $@

.PHONY: bootstrap
bootstrap: bpl
	rm -f bootstrap/bpl
	cp bpl bootstrap/bpl
	bazel build //:bin_main
	rm -f bpl
	cp bazel-bin/bin_main bpl
	chmod +w bpl
