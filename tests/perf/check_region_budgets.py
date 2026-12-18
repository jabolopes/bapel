#!/usr/bin/env python3
"""Full-compiler region budget regression test.

Runs `./bpl build --codegen-only --stats bin.main` and verifies that every
region's peak and total allocated bytes stay within `region_budgets.txt`
and that all backing chunks are freed (`chunk_allocs == chunk_frees`).
"""

import os
import subprocess
import sys


def load_budgets(path: str) -> dict[str, tuple[int, int]]:
    budgets: dict[str, tuple[int, int]] = {}
    with open(path, "r", encoding="utf-8") as f:
        for raw in f:
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            parts = line.split()
            if len(parts) != 3:
                raise ValueError(f"Invalid budget line: {raw!r}")
            budgets[parts[0]] = (int(parts[1]), int(parts[2]))
    return budgets


def fmt_bytes(n: int) -> str:
    if n >= 1024 * 1024:
        return f"{n / (1024 * 1024):.1f} MB"
    if n >= 1024:
        return f"{n / 1024:.1f} KB"
    return f"{n} B"


def main() -> int:
    repo_root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    bpl_bin = os.path.join(repo_root, "bpl")
    budgets_path = os.path.join(repo_root, "tests", "perf", "region_budgets.txt")

    if not os.path.exists(bpl_bin):
        print(f"ERROR: {bpl_bin} not found. Run `make bpl` first.", file=sys.stderr)
        return 1

    budgets = load_budgets(budgets_path)
    proc = subprocess.run(
        [bpl_bin, "build", "--codegen-only", "--stats", "bin.main"],
        cwd=repo_root,
        capture_output=True,
        text=True,
    )
    if proc.returncode != 0:
        print("ERROR: bpl build --codegen-only --stats bin.main failed:", file=sys.stderr)
        print(proc.stdout, file=sys.stderr)
        print(proc.stderr, file=sys.stderr)
        return proc.returncode

    observed: dict[str, dict[str, int]] = {}
    phase_ms = None
    for line in proc.stderr.splitlines():
        if line.startswith("PHASE "):
            for tok in line.split()[1:]:
                if tok.startswith("ms="):
                    phase_ms = int(tok.split("=", 1)[1])
        elif line.startswith("REGION "):
            parts = line.split()
            name = parts[1]
            kv = {}
            for tok in parts[2:]:
                k, v = tok.split("=", 1)
                kv[k] = int(v)
            observed[name] = kv

    if not observed:
        print("ERROR: no REGION stats lines found in stderr.", file=sys.stderr)
        return 1

    failures: list[str] = []
    print(f"Region budget check (compile_and_codegen: {phase_ms} ms):")
    print(f"  {'Region':<22} {'Peak':>10} {'Limit':>10} {'Total':>10} {'Limit':>10} {'Status':>8}")
    for name, stats in sorted(observed.items()):
        peak = stats["peak"]
        total = stats["total"]
        ca = stats["chunk_allocs"]
        cf = stats["chunk_frees"]
        if ca != cf:
            failures.append(f"{name}: leaked chunks (chunk_allocs={ca} != chunk_frees={cf})")

        if name not in budgets:
            failures.append(f"{name}: no budget configured in tests/perf/region_budgets.txt")
            print(f"  {name:<22} {fmt_bytes(peak):>10} {'N/A':>10} {fmt_bytes(total):>10} {'N/A':>10} {'FAIL':>8}")
            continue

        max_peak, max_total = budgets[name]
        ok = peak <= max_peak and total <= max_total
        status = "OK" if ok else "FAIL"
        if not ok:
            failures.append(
                f"{name}: peak={peak} (limit {max_peak}), total={total} (limit {max_total})"
            )
        print(
            f"  {name:<22} {fmt_bytes(peak):>10} {fmt_bytes(max_peak):>10} "
            f"{fmt_bytes(total):>10} {fmt_bytes(max_total):>10} {status:>8}"
        )

    if failures:
        print("\nFAILED region budget checks:", file=sys.stderr)
        for msg in failures:
            print(f"  - {msg}", file=sys.stderr)
        return 1

    print("\nAll region budgets PASSED.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
