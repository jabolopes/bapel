implements bin.main

imports {
  bapel.collections
  bapel.core
  bapel.os
  bapel.region
}

fn isLinkFlag(flag: String) -> bool {
  flag.starts_with "-l" || flag.starts_with "-L" || flag.starts_with "-Wl," || flag == "-pthread"
}

fn vecContains(v: &Vec String, s: String) -> bool {
  for item in v {
    if String.eq (item, s) {
      return true;
    }
  }
  false
}

scope ['r: Region] {
  fn concat2(reg: RegionHandle 'r, a: String, b: String) -> String 'r {
    let sb = StringBuilder.mk reg;
    sb.append a;
    sb.append b;
    sb.freeze ()
  }

  fn replaceChar(reg: RegionHandle 'r, s: String, from: i8, to: i8) -> String 'r {
    let sb = StringBuilder.mk reg;
    let n = s.size ();
    for i in Range.mk (0, n) {
      let c = s.at i;
      if c == from {
        sb.append_char to;
      } else {
        sb.append_char c;
      }
    }
    sb.freeze ()
  }

  fn moduleToBazelTarget(reg: RegionHandle 'r, modName: String) -> String 'r {
    if modName.starts_with "//" || modName.starts_with ":" {
      modName.clone_into reg
    } else {
      concat2 (reg, "//:", replaceChar (reg, modName, '.', '_'))
    }
  }

  fn cmd_build(
    reg: RegionHandle 'r,
    args: &Vec 'r (String 'r),
    _codegenOnly: bool,
    _showStats: bool,
    san: bool
  ) -> i32 {
    if args.size () < 3 {
      print "Usage: bpl build [--san] <module>";
      return 1;
    }
    let cmd = Vec.mk reg;
    cmd.push ("build".clone_into reg);
    if san {
      cmd.push ("--config=san".clone_into reg);
    }
    let n = args.size ();
    for i in Range.mk (2, n) {
      cmd.push (moduleToBazelTarget (reg, args.get i));
    }
    let (rc, out) = exec (reg, "bazel", &cmd);
    if !(out.empty ()) {
      print out;
    }
    i64_to_i32 rc
  }
}
