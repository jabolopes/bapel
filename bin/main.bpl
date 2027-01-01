pub module bin.main

imports {
  bapel.args
  bapel.collections
  bapel.core
  bapel.region
}

impls {
  "cmd_build.bpl"
  "cmd_cc.bpl"
  "cmd_gen.bpl"
  "cmd_parse.bpl"
  "cmd_query.bpl"
  "cmd_test.bpl"
}

scope ['s: Region] {
  fn getSubArgs(reg: RegionHandle 's, args: &Vec 's (String 's), start: i64) -> Vec 's (String 's) {
    let sub = Vec.mk reg;
    let n = args.size ();
    for i in Range.mk (start, n) {
      sub.push (args.get i);
    }
    sub
  }
}

pub fn main(argc: Argc, argv: Argv) -> i32 {
  init (argc, argv);
  let showStats = false;
  let rc: i32 = region main_reg : Global {
    let rawArgs = get_args main_reg;
    let args = Vec.mk main_reg;
    let passArgs = Vec.mk main_reg;
    let codegenOnly = false;
    let san = false;
    let afterDashDash = false;
    let rawCount = rawArgs.size ();
    for i in Range.mk (0, rawCount) {
      let a = rawArgs.get i;
      if afterDashDash {
        passArgs.push a;
      } else if i > 0 && a == "--" {
        afterDashDash <- true;
      } else if i > 0 && a == "--stats" {
        showStats <- true;
        region_stats_enable ();
      } else if i > 0 && a == "--codegen-only" {
        codegenOnly <- true;
      } else if i > 0 && a == "--san" {
        san <- true;
      } else {
        args.push a;
      };
    }

    if args.size () < 2 {
      print "expected subcommand, e.g., 'parse', 'cc', 'build', 'test', 'query'";
      return 1;
    }

    let command = args.get 1;
    match {
      command == "cc" => cmd_cc (main_reg, &args, showStats),
      command == "gen" => cmd_gen (main_reg, &args),
      command == "build" => cmd_build (main_reg, &args, codegenOnly, showStats, san),
      command == "test" => cmd_test (main_reg, &args, &passArgs, showStats, san),
      command == "query" => cmd_query &args,
      command == "parse" => cmd_parse (main_reg, &args),
      _ => {
        print (concat2 (main_reg, "unknown command: ", command));
        1
      }
    }
  };
  if showStats {
    region_stats_dump ();
  }
  rc
}
