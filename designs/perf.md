# Compiler Performance, Region Hygiene, and Continuous Profiling

## Motivation

During a recent performance investigation of `bpl build bin.main`, we discovered that `StringBuilder::append` in `bapel/region_runtime.h` was growing its buffer linearly instead of geometrically, causing `bpl cc bapel/compiler/ts.bpl` to allocate **13.6 GB** and take **17.4s** (`1m19s` for a full build). Fixing that single bug dropped `ts.bpl` codegen to **1.10s / 406 MB** and a warm `bpl build bin.main` to **4.7s** (`20.4s` clean).

Two lessons came out of this:
1. **Region lifetimes in the compiler are still too coarse**: most allocations go into a single `session_reg` that lives for the entire `bpl` invocation, leaving ~406 MB live for a single module (`ts.bpl`).
2. **We had no automated visibility into memory or per-phase timing**: an $O(N^2)$ allocation bug went unnoticed until build times became painful.

Because every allocation in Bapel goes through `bapel::Region`, we can add lightweight instrumentation directly in the runtime, enforce memory/region invariants in `tests/test_runner`, and systematically tighten region lifetimes across the compiler.

---

## Baseline Benchmarks

Measured on `main` after the `StringBuilder` geometric-growth fix (`1022af59`):

| Benchmark | Wall Time | User / Sys | Peak RSS |
|---|---|---|---|
| `./bpl cc bapel/compiler/ts.bpl` | `1.10s` | `0.81s` / `0.27s` | `406 MB` |
| `./bpl build bin.main` (clean Bazel) | `20.4s` | `1.88s` / `0.94s` | — |
| `./bpl build bin.main` (warm Bazel) | `4.7s` | `1.78s` / `0.90s` | — |
| Bazel `--spawn_strategy=local` (C++ only, clean) | `17.1s` | — | — |
| Unity `clang++ -O0` (C++ only, clean) | `15.5s` | `14.1s` / `1.2s` | — |

Key takeaway: default `./bpl build` with Bazel on a warm cache (`4.7s`) is already the fastest build mode (~2.8s Bapel frontend+codegen + ~1.9s Bazel). Clean C++ compilation (~15–17s) is dominated by `clang++` compiling generated C++ (see `designs/features.md` Section 30: preserving type alias names).

---

## Part 1: Built-in Region Instrumentation & `--stats`

### 1.1 Runtime Counters, Independent Allocators, & Hierarchical Region Tree (`bapel/region_runtime.h`)
Because every Bapel region has a name and a parent (`region child : parent { ... }`), regions form a **compile-time lifetime hierarchy** rooted at `Global`.

**Independent allocators per region**:
- Currently, `cpp_term.bpl` constructs child regions with `__reg_parent.alloc` as the upstream `memory_resource`. Because `monotonic_buffer_resource::do_deallocate` is a no-op, child regions never release memory until their parent exits.
- Fix: decouple lifetime hierarchy from backing allocation. Every `region` uses its own independent `CountingResource(std::pmr::new_delete_resource())` as its upstream allocator, while passing `&parent` for the logical stats hierarchy. Exiting any region immediately frees its backing chunks back to the OS/heap.

Add lightweight counters to `bapel::Region`:
- `uint64_t bytes_allocated() const` — total bytes requested via `try_alloc_raw`.
- `uint64_t alloc_count() const` — total allocation calls.
- `uint64_t chunk_allocs() const`, `uint64_t chunk_frees() const`, `uint64_t chunk_bytes() const` — tracked via the per-region `CountingResource` wrapping `std::pmr::new_delete_resource()`. This directly measures backing-chunk heap/OS pressure (large chunks >128 KB in glibc map to `mmap`/`munmap`).

Incrementing two `uint64_t` fields in `try_alloc_raw` has negligible overhead and gives exact, **100% deterministic** allocation metrics (independent of OS allocator / RSS noise).

When stats tracking is enabled (`--stats`):
- Codegen passes the region's name and parent pointer when constructing `bapel::Region` (e.g., `bapel::Region foo(&__arena_foo, "foo", &parent)`).
- On destruction, each `Region` rolls up its stats into a global stats tree keyed by `(parent_path, name)`, recording:
  - `instances` — how many times that region was entered
  - `total_bytes` — sum of `bytes_allocated` across all instances
  - `peak_bytes` — max `bytes_allocated` of any single instance
  - `alloc_count` — total allocation calls
  - `chunk_allocs` / `chunk_frees` / `chunk_bytes` — upstream backing-chunk allocations/deallocations
- At process exit, print the hierarchy in a clean, stable, machine-parseable format (one line per region path, e.g. `REGION Global/session_reg/mod_reg instances=14 peak=47185920 total=325058560 allocs=... chunks=...`) so `tests/perf/` can parse it without brittle box-drawing parsing.

### 1.2 Per-Phase Profiling (`bpl --stats`)
Add a `--stats` flag to `bpl` (backed by a small `monotonic_now_ns() -> i64` FFI in `bapel/os.bpl`) that records wall time per phase (Parse, Normalize/Resolve, Typecheck/Infer, Codegen, Bazel) alongside the hierarchical region stats, printing a compact summary to `stderr` at exit.

---

## Part 2: Automated Regression Tests & Continuous Profiling

### 2.1 Full-Compiler Region Budget Test (`tests/perf/`)
Add an automated test in `tests/perf/` that compiles the entire compiler itself (`bin.main`) — the largest Bapel program in the repo — with `--stats` (using a `--codegen-only` / no-Bazel mode so it runs in ~2.8s) and checks every region path in the tree against a checked-in budget table:
- `Global`: **0 B** (compiler passes must never leak into `Global`).
- Each named region path (`session_reg`, `session_reg/mod_reg`, `session_reg/mod_reg/tc`, `session_reg/mod_reg/emit_reg`, etc.): `peak_bytes` and `total_bytes` must be `<=` its configured limit.
- Budgets are set with ~20–30% headroom above current baseline so normal feature additions don't cause churn, while real regressions ($O(N^2)$ allocations, leaking into `Global` or `session_reg`) fail loudly and pinpoint the exact region.
- As we tighten region lifetimes in Phase 2, we tighten the corresponding budgets in the table.

### 2.2 Unit-Level Region Hygiene Tests (`tests/test_runner`)
- **Zero-Global-Allocation Test**: Assert `bapel::global_region().bytes_allocated() == 0` across unit test passes (parse, normalize, typecheck, codegen).
- **BoundedArena Test**: Run a compiler pass inside a `BoundedArena` with a fixed memory cap to verify graceful behavior and hard upper bounds.

### 2.3 Benchmark Target (`make bench`)
Add a `make bench` target that runs:
- `./bpl cc bapel/compiler/ts.bpl` with `--stats` and `/usr/bin/time -v`
- `./bpl build bin.main` with `--stats`

Outputs a single-line summary (wall time, peak RSS, bytes allocated per region) so performance can be checked before/after compiler changes or tracked in CI.

---

## Part 3: Tightening Compiler Region Lifetimes

Currently, `bin/main.bpl` creates a single `session_reg` that holds parsed ASTs, IR modules, typecheck intermediates, and generated C++ strings for the entire invocation.

### 3.1 Per-File Codegen Region (`bin/codegen.bpl`)
- **Problem**: `print_module_to_string(mod_reg, mod, mode)` allocates `CppPrinter` maps/sets, hoisted IR, anonymous types, and the final C++ string into `mod_reg` (`session_reg`), even though the string is written to disk immediately.
- **Fix**: Wrap each emitted file (`.h`, `_private.h`, `.cc`) in a temporary `region emit_reg : Global` (or child of `mod_reg`) so all codegen memory is reclaimed immediately after writing the file.
- **Note**: Requires `print_module_to_string` to take separate `mod_reg` (for reading `IrModule 'm`) and `out_reg` (for scratch/output allocations), or `CppPrinter` to allocate into `emit_reg`.

### 3.2 Module Region vs. Session Region (`CompQuerier` / `bin/main.bpl`)
- **Problem**: During `bpl build`, every module's full AST, un-normalized IR, and internal function bodies stay alive in `session_reg` for the entire build.
- **Fix**:
  - Keep only each module's **exported interface** (`exported_decls`) in `session_reg` for downstream modules.
  - Allocate each module's full AST, normalization, typechecking, and codegen in a **module-scoped region** that is destroyed once the module's `.h` / `_private.h` / `.cc` files are written.

### 3.3 Decl-Local / Pass-Local Scratch Regions (`bapel/compiler/ts/`)
- **Problem**: During type inference, unification, and type reduction (`infer_term`, `reduce_type`, `substitute_type`), thousands of intermediate `IrType`s, `Constraint`s, and `Map`s are allocated into `ctx.mod_reg` and live for the entire module.
- **Fix**: Profile with `--stats` first to see which pass allocates the most bytes in `ts.bpl` (~406 MB), then introduce decl-local or pass-local scratch regions where the payoff is largest.

---

## Implementation Plan

1. **Phase 1 — Hierarchical `--stats`**:
   - Add `bytes_allocated()` / `alloc_count()` and optional parent-tracked stats tree to `bapel::Region` in `bapel/region_runtime.h`.
   - Pass region name & parent pointer in C++ codegen for `region name : parent { ... }`.
   - Add `--stats` and `--codegen-only` flags to `bpl` to dump the region hierarchy.
   - Update `tests/testdata/cpp_printer/` golden files for the updated `region` codegen, and bootstrap `bpl`.
2. **Phase 2 — Tighten Compiler Region Lifetimes**:
   - **Per-file codegen region**: Decouple `out_reg` from `mod_reg` in `bapel/compiler/codegen/` and `bin/codegen.bpl` so each emitted file uses a temporary `emit_reg`.
   - **Module vs. session region**: Split module-local data from session-level exported interfaces in `CompQuerier` and `bin/main.bpl`.
   - **Hot-pass scratch regions**: Use `--stats` output to target the largest remaining allocators in `bapel/compiler/ts/` or `comp/`.
3. **Phase 3 — Automated Tests & `make bench`**:
   - Add the full-compiler region budget test in `tests/perf/` against the tightened region hierarchy.
   - Add unit-level `Global == 0` and `BoundedArena` tests in `tests/`.
   - Add `make bench`.
4. **Phase 4 — Preserve Type Alias Names During Elaboration** (see `designs/features.md` Section 30):
   - Avoid unfolding large `struct`/`variant` type aliases (`IrType`, `IrTerm`, `CppPrinter`, `Context`) into giant `IrType` trees during `reduce_type`/`subtype`/`unify`, cutting both per-module memory (~373 MB on `ts.bpl`) and clean C++ compile time (~15–17s).
