#!/usr/bin/env python3
"""Unified compiler benchmark and performance budget checker (`make bench`).

Runs:
  1. `bpl cc --stats bapel/compiler/ts.bpl` (informational)
  2. `bpl build --codegen-only --stats bin.main` (enforces memory, timing,
     and LOC/s throughput budgets from `tests/perf/budgets.txt`)
"""

import glob
import os
import subprocess
import sys


def load_budgets(path: str) -> tuple[dict[str, tuple[int, int]], dict[str, int]]:
    regions: dict[str, tuple[int, int]] = {}
    metrics: dict[str, int] = {}
    with open(path, "r", encoding="utf-8") as f:
        for raw in f:
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            parts = line.split()
            if parts[0] == "region" and len(parts) == 4:
                regions[parts[1]] = (int(parts[2]), int(parts[3]))
            elif len(parts) == 2:
                metrics[parts[0]] = int(parts[1])
            else:
                raise ValueError(f"Invalid budget line: {raw!r}")
    return regions, metrics


def count_loc(repo_root: str, patterns: list[str]) -> int:
    total = 0
    seen: set[str] = set()
    for pat in patterns:
        for path in glob.glob(os.path.join(repo_root, pat), recursive=True):
            if path in seen:
                continue
            seen.add(path)
            with open(path, "r", encoding="utf-8") as f:
                total += sum(1 for _ in f)
    return total


def fmt_bytes(n: int) -> str:
    if n >= 1024 * 1024 * 1024:
        return f"{n / (1024 * 1024 * 1024):.2f} GB"
    if n >= 1024 * 1024:
        return f"{n / (1024 * 1024):.1f} MB"
    if n >= 1024:
        return f"{n / 1024:.1f} KB"
    return f"{n} B"


def fmt_count(n: int) -> str:
    if n >= 1_000_000:
        return f"{n / 1_000_000:.2f}M"
    if n >= 1_000:
        return f"{n / 1_000:.1f}K"
    return str(n)


def execute(repo_root: str, cmd: list[str]) -> tuple[int, dict[str, str], dict[str, dict[str, int]], list[tuple[str, int]], dict[str, int], str]:
    full_cmd = [
        "/usr/bin/time",
        "-f",
        "TIME wall=%e user=%U sys=%S max_rss_kb=%M",
        *cmd,
    ]
    proc = subprocess.run(
        full_cmd,
        cwd=repo_root,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.PIPE,
        text=True,
    )
    timing: dict[str, str] = {}
    regions: dict[str, dict[str, int]] = {}
    phases: list[tuple[str, int]] = []
    mem: dict[str, int] = {}
    for line in proc.stderr.splitlines():
        if line.startswith("TIME "):
            for tok in line.split()[1:]:
                k, v = tok.split("=", 1)
                timing[k] = v
        elif line.startswith("PHASE "):
            parts = line.split()
            if len(parts) >= 3 and parts[2].startswith("ms="):
                phases.append((parts[1], int(parts[2].split("=", 1)[1])))
        elif line.startswith("MEM "):
            for tok in line.split()[1:]:
                k, v = tok.split("=", 1)
                mem[k] = int(v)
        elif line.startswith("REGION "):
            parts = line.split()
            name = parts[1]
            kv = {}
            for tok in parts[2:]:
                k, v = tok.split("=", 1)
                kv[k] = int(v)
            regions[name] = kv
    return proc.returncode, timing, regions, phases, mem, proc.stderr


def run_bench(
    repo_root: str,
    title: str,
    cmd: list[str],
    loc: int,
    region_budgets: dict[str, tuple[int, int]] | None = None,
    metric_budgets: dict[str, int] | None = None,
) -> int:
    rc, timing, regions, phases, mem, stderr = execute(repo_root, cmd)
    if rc != 0:
        print(f"ERROR: {title} failed (exit {rc}):", file=sys.stderr)
        print(stderr, file=sys.stderr)
        return rc

    # Retry once if a timing/throughput budget failed due to transient CPU load.
    if metric_budgets:
        user_s = float(timing.get("user", "0") or 0)
        user_ms = int(round(user_s * 1000))
        loc_per_sec = int(round(loc / user_s)) if user_s > 0 else 0
        max_user_ms = metric_budgets.get("max_user_ms")
        min_loc_s = metric_budgets.get("min_loc_per_sec")
        if (max_user_ms is not None and user_ms > max_user_ms) or (
            min_loc_s is not None and loc_per_sec < min_loc_s
        ):
            rc, timing, regions, phases, mem, stderr = execute(repo_root, cmd)
            if rc != 0:
                print(f"ERROR: {title} failed on retry (exit {rc}):", file=sys.stderr)
                print(stderr, file=sys.stderr)
                return rc

    wall_s = float(timing.get("wall", "0") or 0)
    user_s = float(timing.get("user", "0") or 0)
    sys_s = float(timing.get("sys", "0") or 0)
    user_ms = int(round(user_s * 1000))
    rss_bytes = int(timing.get("max_rss_kb", "0")) * 1024
    loc_per_sec_wall = int(round(loc / wall_s)) if wall_s > 0 else 0
    loc_per_sec_user = int(round(loc / user_s)) if user_s > 0 else 0

    print(f"\n=== {title} ===")
    print(
        f"  Wall: {wall_s:.2f}s  |  User: {user_s:.2f}s  |  Sys: {sys_s:.2f}s  |  "
        f"Peak RSS: {fmt_bytes(rss_bytes)}"
    )
    print(
        f"  Throughput: {loc_per_sec_wall:,} LOC/s wall, {loc_per_sec_user:,} LOC/s user "
        f"({loc:,} LOC)"
    )
    if phases:
        phase_str = "  |  ".join(f"{name}={ms}ms" for name, ms in phases)
        print(f"  Phases:     {phase_str}")
    if mem:
        tot_mem = mem.get("total_ms", 0)
        pct = (tot_mem / (wall_s * 1000) * 100.0) if wall_s > 0 else 0.0
        print(
            f"  MemMgmt:    chunk_alloc={mem.get('chunk_alloc_ms', 0)}ms  |  "
            f"chunk_free={mem.get('chunk_free_ms', 0)}ms  |  "
            f"defer={mem.get('defer_ms', 0)}ms  |  "
            f"total={tot_mem}ms ({pct:.1f}% of wall)"
        )

    failures: list[str] = []
    if metric_budgets:
        max_user_ms = metric_budgets.get("max_user_ms")
        if max_user_ms is not None:
            ok = user_ms <= max_user_ms
            if not ok:
                failures.append(f"user time: {user_ms} ms (limit {max_user_ms} ms)")
            print(f"  Timing budget:     user={user_ms} ms <= {max_user_ms} ms  [{'OK' if ok else 'FAIL'}]")
        min_loc_s = metric_budgets.get("min_loc_per_sec")
        if min_loc_s is not None:
            ok = loc_per_sec_user >= min_loc_s
            if not ok:
                failures.append(
                    f"throughput: {loc_per_sec_user:,} LOC/s (min {min_loc_s:,} LOC/s)"
                )
            print(
                f"  Throughput budget: {loc_per_sec_user:,} LOC/s >= {min_loc_s:,} LOC/s  "
                f"[{'OK' if ok else 'FAIL'}]"
            )

    if region_budgets is not None:
        if not regions:
            print("ERROR: no REGION stats lines found in stderr.", file=sys.stderr)
            return 1
        print(
            f"  {'Region':<22} {'Inst':>5} {'Peak':>10} {'Limit':>10} "
            f"{'Total':>10} {'Limit':>10} {'Chunks':>9} {'Status':>7}"
        )
        for name, s in sorted(regions.items()):
            peak = s["peak"]
            total = s["total"]
            ca = s["chunk_allocs"]
            cf = s["chunk_frees"]
            chunks = f"{ca}/{cf}"
            if ca != cf:
                failures.append(f"{name}: leaked chunks (chunk_allocs={ca} != chunk_frees={cf})")
            if name not in region_budgets:
                failures.append(f"{name}: no budget configured in tests/perf/budgets.txt")
                print(
                    f"  {name:<22} {s['instances']:>5} {fmt_bytes(peak):>10} {'N/A':>10} "
                    f"{fmt_bytes(total):>10} {'N/A':>10} {chunks:>9} {'FAIL':>7}"
                )
                continue
            max_peak, max_total = region_budgets[name]
            ok = peak <= max_peak and total <= max_total and ca == cf
            if not ok:
                failures.append(
                    f"{name}: peak={peak} (limit {max_peak}), total={total} (limit {max_total})"
                )
            print(
                f"  {name:<22} {s['instances']:>5} {fmt_bytes(peak):>10} {fmt_bytes(max_peak):>10} "
                f"{fmt_bytes(total):>10} {fmt_bytes(max_total):>10} {chunks:>9} "
                f"{'OK' if ok else 'FAIL':>7}"
            )
    else:
        print(
            f"  {'Region':<22} {'Inst':>6} {'Peak':>10} {'Total':>10} "
            f"{'Allocs':>9} {'Chunks':>8} {'ChunkBytes':>11}"
        )
        for name, s in sorted(regions.items()):
            chunks = f"{s['chunk_allocs']}/{s['chunk_frees']}"
            print(
                f"  {name:<22} {s['instances']:>6} {fmt_bytes(s['peak']):>10} "
                f"{fmt_bytes(s['total']):>10} {fmt_count(s['allocs']):>9} "
                f"{chunks:>8} {fmt_bytes(s['chunk_bytes']):>11}"
            )

    if failures:
        print("\nFAILED performance budget checks:", file=sys.stderr)
        for msg in failures:
            print(f"  - {msg}", file=sys.stderr)
        return 1
    if region_budgets is not None:
        print("\nAll performance budgets PASSED.")
    return 0


def main() -> int:
    repo_root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    bpl_bin = os.path.join(repo_root, "bpl")
    budgets_path = os.path.join(repo_root, "tests", "perf", "budgets.txt")

    if not os.path.exists(bpl_bin):
        print(f"ERROR: {bpl_bin} not found. Run `make bpl` first.", file=sys.stderr)
        return 1

    region_budgets, metric_budgets = load_budgets(budgets_path)
    ts_loc = count_loc(repo_root, ["bapel/compiler/ts.bpl", "bapel/compiler/ts/*.bpl"])
    all_loc = count_loc(repo_root, ["bapel/**/*.bpl", "bin/**/*.bpl"])

    rc = run_bench(
        repo_root,
        "bpl cc bapel/compiler/ts.bpl",
        [bpl_bin, "cc", "--stats", "bapel/compiler/ts.bpl"],
        ts_loc,
    )
    if rc != 0:
        return rc

    rc = run_bench(
        repo_root,
        "bpl build --codegen-only bin.main",
        [bpl_bin, "build", "--codegen-only", "--stats", "bin.main"],
        all_loc,
        region_budgets=region_budgets,
        metric_budgets=metric_budgets,
    )
    print()
    return rc


if __name__ == "__main__":
    sys.exit(main())
