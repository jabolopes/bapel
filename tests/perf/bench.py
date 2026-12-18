#!/usr/bin/env python3
"""Formatted compiler benchmark runner (`make bench`)."""

import os
import subprocess
import sys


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


def run_bench(repo_root: str, title: str, cmd: list[str]) -> int:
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
    if proc.returncode != 0:
        print(f"ERROR: {title} failed (exit {proc.returncode}):", file=sys.stderr)
        print(proc.stderr, file=sys.stderr)
        return proc.returncode

    timing: dict[str, str] = {}
    regions: dict[str, dict[str, int]] = {}
    for line in proc.stderr.splitlines():
        if line.startswith("TIME "):
            for tok in line.split()[1:]:
                k, v = tok.split("=", 1)
                timing[k] = v
        elif line.startswith("REGION "):
            parts = line.split()
            name = parts[1]
            kv = {}
            for tok in parts[2:]:
                k, v = tok.split("=", 1)
                kv[k] = int(v)
            regions[name] = kv

    rss_bytes = int(timing.get("max_rss_kb", "0")) * 1024
    print(f"\n=== {title} ===")
    print(
        f"  Wall: {timing.get('wall', '?')}s  |  "
        f"User: {timing.get('user', '?')}s  |  "
        f"Sys: {timing.get('sys', '?')}s  |  "
        f"Peak RSS: {fmt_bytes(rss_bytes)}"
    )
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
    return 0


def main() -> int:
    repo_root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    bpl_bin = os.path.join(repo_root, "bpl")
    if not os.path.exists(bpl_bin):
        print(f"ERROR: {bpl_bin} not found. Run `make bpl` first.", file=sys.stderr)
        return 1

    benchmarks = [
        ("bpl cc bapel/compiler/ts.bpl", [bpl_bin, "cc", "--stats", "bapel/compiler/ts.bpl"]),
        ("bpl build --codegen-only bin.main", [bpl_bin, "build", "--codegen-only", "--stats", "bin.main"]),
    ]
    for title, cmd in benchmarks:
        rc = run_bench(repo_root, title, cmd)
        if rc != 0:
            return rc
    print()
    return 0


if __name__ == "__main__":
    sys.exit(main())
