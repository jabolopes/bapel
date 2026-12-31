CXX ?= g++
CXXFLAGS ?= -std=c++20 -O2 -Wall -Wextra
LDFLAGS ?= -lprotoc -lprotobuf

.PHONY: all clean

all: protoc-gen-bapel

protoc-gen-bapel: protoc_gen_bapel.cc
	$(CXX) $(CXXFLAGS) $< $(LDFLAGS) -o $@

clean:
	rm -f protoc-gen-bapel
