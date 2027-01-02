implements bin.main

imports {
  bapel.collections
  bapel.core
  bapel.format
  bapel.os
  bapel.region
}

scope ['r: Region] {
  fn cmd_test(
    reg: RegionHandle 'r,
    args: &Vec 'r (String 'r),
    passArgs: &Vec 'r (String 'r),
    san: bool
  ) -> i32 {
    let cmd = Vec.mk reg;
    cmd.push ("test".clone_into reg);
    if san {
      cmd.push ("--config=san".clone_into reg);
    }
    if args.size () < 3 {
      cmd.push ("//...".clone_into reg);
    } else {
      let n = args.size ();
      for i in Range.mk (2, n) {
        cmd.push (moduleToBazelTarget (reg, args.get i));
      }
    }
    for pa in passArgs {
      cmd.push (format_string (reg, "--test_arg={pa}"));
    }
    let (rc, out) = exec (reg, "bazel", &cmd);
    if !(out.empty ()) {
      print out;
    }
    cast [i32, i64] rc
  }
}
