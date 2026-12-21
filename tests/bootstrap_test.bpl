module tests.bootstrap_test

imports {
  bapel.core
  bapel.format
  bapel.fs
  bapel.region
  tests.test_util
}

fn run_step ['r: Region](reg: RegionHandle 'r, label: String Static, cmd: String Static) -> bool {
  let res = run_cmd (reg, cmd);
  if res.0 != 0 {
    let err_out = Stderr.mk ();
    let out = res.1;
    format (&err_out, "FAIL: bootstrap {label} failed ({cmd}):\n{out}\n");
    false
  } else {
    true
  }
}

pub fn main () -> i32 {
  region reg : Global {
    let err_out = Stderr.mk ();
    remove "out/bpl.stage1";
    remove "out/bpl.stage2";

    if !(run_step (reg, "stage1", "./bootstrap/bpl build bin.main")) {
      return 1;
    };
    if !(copy ("out/bin.main", "out/bpl.stage1")) {
      format (&err_out, "FAIL: failed to copy out/bin.main to out/bpl.stage1\n");
      return 1;
    };

    if !(run_step (reg, "stage2", "./out/bpl.stage1 build bin.main")) {
      remove "out/bpl.stage1";
      return 1;
    };
    if !(copy ("out/bin.main", "out/bpl.stage2")) {
      format (&err_out, "FAIL: failed to copy out/bin.main to out/bpl.stage2\n");
      remove "out/bpl.stage1";
      return 1;
    };

    if !(run_step (reg, "stage3", "./out/bpl.stage2 build bin.main")) {
      remove "out/bpl.stage1";
      remove "out/bpl.stage2";
      return 1;
    };

    let ok = run_step (reg, "fixed-point cmp", "cmp out/bpl.stage2 out/bin.main");
    remove "out/bpl.stage1";
    remove "out/bpl.stage2";
    if !ok { 1 } else { 0 }
  }
}
