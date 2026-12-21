implements bin.main

imports {
  bapel.collections
  bapel.core
  bapel.format
  bapel.fs
  bapel.os
  bapel.region
}

fn cmd_test ['r: Region](
  reg: RegionHandle 'r,
  args: &Vec 'r (String 'r),
  passArgs: &Vec 'r (String 'r),
  showStats: bool,
  san: bool
) -> i32 {
  let count = args.size ();
  if count < 3 {
    print [String Static] "usage: bpl test [--san] <module...> [-- <args...>]";
    return 1;
  };

  let out = Stdout.mk ();
  let err_out = Stderr.mk ();
  let total = count - 2;
  let passed: i64 = 0;
  let failed: i64 = 0;
  for i in Range.mk (2, count) {
    let target = args.get i;
    let berr = build (reg, target, false, showStats, san);
    if berr != 0 {
      format (&err_out, "FAIL {target} (build failed)\n");
      failed <- failed + 1;
      continue;
    };

    let binPath = if san {
      concat2 (reg, join (reg, "./out", target), ".san")
    } else {
      join (reg, "./out", target)
    };
    let t0 = monotonic_now_ns ();
    let res = exec (reg, binPath, passArgs);
    let t1 = monotonic_now_ns ();
    let ms = (t1 - t0) / 1000000;
    let output = res.1;

    if res.0 != 0 {
      let code = res.0;
      format (&err_out, "FAIL {target} (exit {code}, {ms}ms)\n");
      if output.size () > 0 {
        format (&err_out, "{output}");
      };
      failed <- failed + 1;
      continue;
    };

    if output.size () > 0 {
      format (&out, "{output}");
    };
    format (&out, "PASS {target} ({ms}ms)\n");
    passed <- passed + 1;
  };
  if total > 1 {
    format (&out, "{passed}/{total} tests passed\n");
  };
  if failed != 0 { 1 } else { 0 }
}
