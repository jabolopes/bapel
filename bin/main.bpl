module bin.main

imports {
  bapel.args
  bapel.collections
  bapel.compiler.codegen.cpp
  bapel.compiler.comp
  bapel.compiler.ir
  bapel.compiler.normalize
  bapel.compiler.parser
  bapel.compiler.ts
  bapel.core
  bapel.format
  bapel.fs
  bapel.os
  bapel.region
  bapel.sync
  bapel.thread
}

impls {
  "codegen.bpl"
  "cmd_test.bpl"
}

type BazelTarget ['r: Region] = struct {
  kind: String 'r,
  name: String 'r,
  srcs: Vec 'r (String 'r),
  hdrs: Vec 'r (String 'r),
  copts: Vec 'r (String 'r),
  linkopts: Vec 'r (String 'r),
  deps: Vec 'r (String 'r)
}

type CompileJob ['s: Region] = struct {
  baseFile: String 's,
  outPath: String 's
}

type JobErrors ['c: Region] = struct {
  errs: Vec 'c (Optional (String 'c))
}

type PhaseTimers = struct {
  normalize_ns: i64,
  typecheck_ns: i64,
  codegen_ns: i64
}

fn ensureWorkspaceSetup() -> bool {
  if !create_directories "out" {
    return false;
  }
  if !write_file ("out/WORKSPACE", "workspace(name = \"bapel_out\")\n") {
    return false;
  }
  if !write_file ("out/MODULE.bazel", "module(name = \"bapel_out\")\nbazel_dep(name = \"rules_cc\", version = \"0.2.17\")\n") {
    return false;
  }
  true
}

fn concat2 ['r: Region, 'a: Region, 'b: Region](reg: RegionHandle 'r, a: String 'a, b: String 'b) -> String 'r {
  let sb = StringBuilder.mk reg;
  sb.append a;
  sb.append b;
  sb.freeze ()
}

fn execInDir ['r: Region, 'c: Region, 'a: Region, 'd: Region](
  reg: RegionHandle 'r,
  cmd: String 'c,
  args: &Vec 'a (String 'a),
  dir: String 'd
) -> (i64, String 'r) {
  let origPath = current_path reg;
  if !set_current_path dir {
    let msg: String 'r = "chdir failed";
    return (-1, msg);
  }
  let res = exec (reg, cmd, args);
  if !set_current_path origPath {
    print [String Static] "Warning: failed to restore CWD";
    ()
  }
  res
}

scope ['r: Region] {
  fn isLinkFlag(flag: String 'r) -> bool {
    flag.starts_with "-l" || flag.starts_with "-L" || flag.starts_with "-Wl," || flag == "-pthread"
  }

  fn appendVectors(dst: &Vec 'r (String 'r), src: &Vec 'r (String 'r)) -> () {
    for item in src {
      dst.push item;
    }
    ()
  }

  fn writeBuildFile(reg: RegionHandle 'r, targets: &Vec 'r (BazelTarget 'r)) -> bool {
    let sb = StringBuilder.mk reg;
    sb.append "load(\"@rules_cc//cc:defs.bzl\", \"cc_binary\", \"cc_library\")\n\n";
    let rc = StringBuilder.mk reg;
    rc.append "build --repo_env=CC=clang --repo_env=CXX=clang++";
    let seen_inc = Vec.mk ['r, String 'r] reg;
    for target in targets {
      format (&sb, "{target.kind}(\n    name = \"{target.name}\",\n");
      writeVector (&sb, "    srcs", &target.srcs);
      writeVector (&sb, "    hdrs", &target.hdrs);
      sb.append "    copts = [\n";
      sb.append "        \"-std=c++20\",\n";
      sb.append "        \"-O3\",\n";
      for opt in target.copts {
        format (&sb, "        \"{opt}\",\n");
        if opt.starts_with "-I" && !vecContains (&seen_inc, opt) {
          seen_inc.push opt;
          format (&rc, " --cxxopt={opt}");
        }
      }
      sb.append "    ],\n";
      writeVector (&sb, "    linkopts", &target.linkopts);
      writeVector (&sb, "    deps", &target.deps);
      sb.append ")\n\n";
    }
    rc.append "\n";
    if !write_file ("out/.bazelrc", rc.freeze ()) {
      return false;
    }
    write_file ("out/BUILD", sb.freeze ())
  }

  fn build(reg: RegionHandle 'r, moduleID: String 'r, codegenOnly: bool, showStats: bool, san: bool) -> i64 {
    if !ensureWorkspaceSetup () {
      print [String Static] "Failed to setup workspace";
      return 1;
    }

    let t0 = monotonic_now_ns ();
    let p0 = parser_ffi::parse_total_ns ();
    let i0 = infer_total_ns ();
    let c0 = typecheck_total_ns ();
    let builtModules = Vec.mk ['r, String 'r] reg;
    let targets = Vec.mk ['r, BazelTarget 'r] reg;
    let timers: PhaseTimers = struct { normalize_ns = 0, typecheck_ns = 0, codegen_ns = 0 };
    let err: i64 = 0;
    region session_reg : Global {
      let session = mk_session_querier session_reg;
      let jobs = Vec.mk [session_reg, CompileJob session_reg] session_reg;
      let norm_err = buildModule (reg, &session, moduleID, &builtModules, true, &targets, &jobs, &timers);
      if norm_err != 0 {
        err <- norm_err;
      } else {
        let opts: TypecheckOptions = struct {
          skip_default_context = false,
          skip_term_typechecker = false,
          skip_undefined_term_checks = false
        };
        let n_jobs = jobs.size ();
        let err_sync: SyncRegion 'r JobErrors = sync region creg : reg [n_jobs] {
          let v = Vec.mk ['creg, Optional (String 'creg)] creg;
          for _ in Range.mk (0, n_jobs) {
            v.push (Optional.none ());
          }
          let je: JobErrors 'creg = struct { errs = v };
          je
        };
        let cg_mu = Mutex.mk ['r, i64] (reg, 0);
        let pool = ThreadPool.global ();
        pool.parallel_for (n_jobs, fn [jobs, &session, opts, err_sync, cg_mu] (i: i64) {
          let job = jobs.get i;
          region mod_reg : Global {
            match comp_normalize_module_in (mod_reg, &session, job.baseFile) {
              ok norm_mod => {
                let (tc_err, typed) = typecheck_module (mod_reg, opts, &norm_mod);
                match tc_err {
                  some e => {
                    let msg = StringBuilder.mk mod_reg;
                    format (&msg, "Typecheck error in {job.baseFile}:\n{e}\n");
                    let s = msg.freeze ();
                    err_sync.lock (
                      fn ['c: Region] [i, s] (creg: RegionHandle 'c, je: &JobErrors 'c) {
                        je.errs.set (i, Optional.some (s.clone_into creg));
                      }
                    );
                  },
                  none _ => {
                    let tc0 = monotonic_now_ns ();
                    let res = compile_typed_module (mod_reg, &typed, job.outPath);
                    let tc1 = monotonic_now_ns ();
                    cg_mu.lock (fn [tc0, tc1] (t: &i64) {
                      *t <- *t + (tc1 - tc0);
                    });
                    if res != 0 {
                      let msg = StringBuilder.mk mod_reg;
                      format (&msg, "Failed to compile: {job.baseFile}\n");
                      let s = msg.freeze ();
                      err_sync.lock (
                        fn ['c: Region] [i, s] (creg: RegionHandle 'c, je: &JobErrors 'c) {
                          je.errs.set (i, Optional.some (s.clone_into creg));
                        }
                      );
                    }
                  }
                }
              },
              err e => {
                let msg = StringBuilder.mk mod_reg;
                format (&msg, "Typecheck error in {job.baseFile}:\n{e}\n");
                let s = msg.freeze ();
                err_sync.lock (
                  fn ['c: Region] [i, s] (creg: RegionHandle 'c, je: &JobErrors 'c) {
                    je.errs.set (i, Optional.some (s.clone_into creg));
                  }
                );
              }
            }
          };
        });
        timers.codegen_ns <- cg_mu.lock (fn (t: &i64) { *t });
        let has_err = err_sync.lock (
          fn ['c: Region] [n_jobs] (creg: RegionHandle 'c, je: &JobErrors 'c) {
            let out = Stderr.mk ();
            let failed = false;
            for i in Range.mk (0, n_jobs) {
              if je.errs.get i is some msg {
                out.write_str msg;
                failed <- true;
              }
            }
            failed
          }
        );
        if has_err {
          err <- 1;
        }
      }
    };
    let t1 = monotonic_now_ns ();
    let p1 = parser_ffi::parse_total_ns ();
    let i1 = infer_total_ns ();
    let c1 = typecheck_total_ns ();
    if showStats {
      let out = Stderr.mk ();
      let parse_ns = p1 - p0;
      let norm_only_ns = if timers.normalize_ns > parse_ns { timers.normalize_ns - parse_ns } else { 0 };
      let parse_ms = parse_ns / 1000000;
      let norm_ms = norm_only_ns / 1000000;
      let infer_ms = (i1 - i0) / 1000000;
      let check_ms = (c1 - c0) / 1000000;
      let cg_ms = timers.codegen_ns / 1000000;
      let total_ms = (t1 - t0) / 1000000;
      format (&out, "PHASE parse ms={parse_ms}\n");
      format (&out, "PHASE normalize ms={norm_ms}\n");
      format (&out, "PHASE infer ms={infer_ms}\n");
      format (&out, "PHASE typecheck ms={check_ms}\n");
      format (&out, "PHASE codegen ms={cg_ms}\n");
      format (&out, "PHASE compile_and_codegen ms={total_ms}\n");
    }
    if err != 0 {
      return err;
    }

    if !writeBuildFile (reg, &targets) {
      print [String Static] "Failed to write BUILD file";
      return 1;
    }

    if codegenOnly {
      return 0;
    }

    let targetName = sanitizeTargetName (reg, moduleID);
    let sb = StringBuilder.mk reg;
    sb.append "/";
    sb.append "/:";
    sb.append targetName;
    let bazelTarget = sb.freeze ();

    let bazelArgs = Vec.mk ['r, String 'r] reg;
    bazelArgs.push "build";
    if san {
      bazelArgs.push "--copt=-O1";
      bazelArgs.push "--copt=-g";
      bazelArgs.push "--copt=-fno-omit-frame-pointer";
      bazelArgs.push "--copt=-fsanitize=address,undefined";
      bazelArgs.push "--linkopt=-fsanitize=address,undefined";
    };
    bazelArgs.push bazelTarget;

    let t2 = monotonic_now_ns ();
    let (bazel_rc, bazel_out) = execInDir (reg, "bazel", &bazelArgs, "out");
    let t3 = monotonic_now_ns ();
    if showStats {
      let ms = (t3 - t2) / 1000000;
      let sb2 = StringBuilder.mk reg;
      format (&sb2, "PHASE bazel ms={ms}");
      eprint [String 'r] (sb2.freeze ());
    }
    if bazel_rc != 0 {
      print [String Static] "Bazel build failed";
      print [String 'r] bazel_out;
      return bazel_rc;
    }

    let bazelBinPath = join (reg, join (reg, "out", "bazel-bin"), targetName);
    let outputPath = if san {
      concat2 (reg, join (reg, "out", moduleID), ".san")
    } else {
      join (reg, "out", moduleID)
    };

    if !copyFile (bazelBinPath, outputPath) {
      print [String Static] "Failed to copy built binary";
      return 1;
    }

    0
  }

  fn getSubArgs(reg: RegionHandle 'r, args: &Vec 'r (String 'r), start: i64) -> Vec 'r (String 'r) {
    let sub = Vec.mk ['r, String 'r] reg;
    let n = args.size ();
    for i in Range.mk (start, n) {
      sub.push (args.get i);
    }
    sub
  }
}

scope ['r: Region, 's: Region] {
  fn copyFile(src: String 'r, dst: String 's) -> bool {
    region tmp : Global {
      let dstDir = parent_path (tmp, dst);
      if !create_directories dstDir {
        false
      } else {
        remove dst;
        copy (src, dst)
      }
    }
  }

  fn replaceChar(reg: RegionHandle 'r, s: String 's, from: i8, to: i8) -> String 'r {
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

  fn sanitizeTargetName(reg: RegionHandle 'r, s: String 's) -> String 'r {
    let sb = StringBuilder.mk reg;
    let n = s.size ();
    for i in Range.mk (0, n) {
      let c = s.at i;
      if c == '.' || c == '/' {
        sb.append_char '_';
      } else {
        sb.append_char c;
      }
    }
    sb.freeze ()
  }

  fn vecContains(v: &Vec 'r (String 'r), s: String 's) -> bool {
    for item in v {
      if String.eq (item, s) {
        return true;
      }
    }
    false
  }

  fn buildImpls(
    reg: RegionHandle 'r,
    implFiles: &Vec 's (String 's),
    baseFileDir: String 'r,
    srcs: &Vec 'r (String 'r),
    hdrs: &Vec 'r (String 'r)
  ) -> i64 {
    for implFile in implFiles {
      let fullImplPath: String 'r = if implFile.starts_with "../" {
        (implFile.substr (3, implFile.size () - 3)).clone_into reg
      } else if exists implFile {
        implFile.clone_into reg
      } else {
        join (reg, baseFileDir, implFile)
      };
      let ext = extension (reg, implFile);
      if ext != ".bpl" {
        let dst = join (reg, "out", fullImplPath);
        if !copyFile (fullImplPath, dst) {
          print [String 'r] (concat2 (reg, "Failed to copy impl: ", fullImplPath));
          return 1;
        }
        if ext == ".cc" || ext == ".cpp" {
          srcs.push fullImplPath;
          ()
        } else if ext == ".h" {
          hdrs.push fullImplPath;
          ()
        }
      }
    }
    0
  }

  fn buildImports(
    reg: RegionHandle 'r,
    session: &CompQuerier 's,
    importModules: &Vec 'r (String 'r),
    builtModules: &Vec 'r (String 'r),
    deps: &Vec 'r (String 'r),
    targets: &Vec 'r (BazelTarget 'r),
    jobs: &Vec 's (CompileJob 's),
    timers: &PhaseTimers
  ) -> i64 {
    for imp in importModules {
      let err = buildModule (reg, session, imp, builtModules, false, targets, jobs, timers);
      if err != 0 {
        return err;
      }
      let sanitized = sanitizeTargetName (reg, imp);
      deps.push (concat2 (reg, ":", sanitized));
    }
    0
  }

  fn buildModule(
    reg: RegionHandle 'r,
    session: &CompQuerier 's,
    moduleID: String 'r,
    builtModules: &Vec 'r (String 'r),
    isRoot: bool,
    targets: &Vec 'r (BazelTarget 'r),
    jobs: &Vec 's (CompileJob 's),
    timers: &PhaseTimers
  ) -> i64 {
    if vecContains (builtModules, moduleID) {
      return 0;
    }

    let mid: ModuleID 's = struct { name = moduleID.clone_into session.reg, pos = Pos.empty () };
    let baseFn = session.finder.base_source_filename (session.reg, &mid);
    let baseFile = baseFn.value.clone_into reg;
    if !exists baseFile {
      print [String 'r] (concat2 (reg, "File not found: ", baseFile));
      return 1;
    }
    let baseFileDir = parent_path (reg, baseFile);

    let baseOutputBasename = replaceChar (reg, moduleID, '.', '/');
    let outPath = join (reg, "out", baseOutputBasename);
    let outHeader = concat2 (reg, outPath, ".h");
    let outDir = parent_path (reg, outHeader);
    if !create_directories outDir {
      print [String 'r] (concat2 (reg, "Failed to create directory: ", outDir));
      return 1;
    }

    let importsList = Vec.mk ['r, String 'r] reg;
    let implsList = Vec.mk ['r, String 'r] reg;
    let coptsList = Vec.mk ['r, String 'r] reg;
    let linkoptsList = Vec.mk ['r, String 'r] reg;
    let tn0 = monotonic_now_ns ();
    let ccRes: i64 = match session.query_module &mid {
      ok mq => {
        let tn1 = monotonic_now_ns ();
        timers.normalize_ns <- timers.normalize_ns + (tn1 - tn0);
        for imp in mq.file_imports {
          let name = imp.name.clone_into reg;
          if !vecContains (&importsList, name) {
            importsList.push name;
          }
        }
        for im in mq.file_impls {
          let resolved_im = session.finder.impl_source_filename (session.reg, &baseFn, &im);
          implsList.push (resolved_im.value.clone_into reg);
        }
        for fl in mq.file_flags {
          let f = fl.value.clone_into reg;
          if isLinkFlag f {
            linkoptsList.push f;
          } else {
            coptsList.push f;
          }
        }
        jobs.push (struct {
          baseFile = baseFile.clone_into session.reg,
          outPath = outPath.clone_into session.reg
        });
        0
      },
      err e => {
        let out = Stderr.mk ();
        format (&out, "Typecheck error in {baseFile}:\n{e}\n");
        1
      }
    };
    if ccRes != 0 {
      return ccRes;
    }

    let deps = Vec.mk ['r, String 'r] reg;
    let err = buildImports (reg, session, &importsList, builtModules, &deps, targets, jobs, timers);
    if err != 0 {
      return err;
    }

    let srcs = Vec.mk ['r, String 'r] reg;
    let hdrs = Vec.mk ['r, String 'r] reg;
    srcs.push (concat2 (reg, baseOutputBasename, ".cc"));
    hdrs.push (concat2 (reg, baseOutputBasename, ".h"));

    let err2 = buildImpls (reg, &implsList, baseFileDir, &srcs, &hdrs);
    if err2 != 0 {
      return err2;
    }

    let targetName = sanitizeTargetName (reg, moduleID);
    if isRoot {
      appendVectors (&srcs, &hdrs);
      let emptyHdrs = Vec.mk ['r, String 'r] reg;
      let target: BazelTarget 'r = struct {
        kind = "cc_binary",
        name = targetName,
        srcs = srcs,
        hdrs = emptyHdrs,
        copts = coptsList,
        linkopts = linkoptsList,
        deps = deps
      };
      targets.push target;
      ()
    } else {
      let target: BazelTarget 'r = struct {
        kind = "cc_library",
        name = targetName,
        srcs = srcs,
        hdrs = hdrs,
        copts = coptsList,
        linkopts = linkoptsList,
        deps = deps
      };
      targets.push target;
      ()
    }

    builtModules.push moduleID;
    0
  }

  fn writeVector(sb: &StringBuilder 'r, label: String 's, v: &Vec 'r (String 'r)) -> () {
    let n = v.size ();
    if n == 0 {
      return ();
    }
    format (sb, "{label} = [\n");
    for item in v {
      format (sb, "        \"{item}\",\n");
    }
    sb.append "    ],\n";
    ()
  }
}

pub fn main(argc: Argc, argv: Argv) -> i32 {
  init (argc, argv);
  let showStats = false;
  let rc: i32 = region main_reg : Global {
    let rawArgs = get_args main_reg;
    let args = Vec.mk [main_reg, String main_reg] main_reg;
    let passArgs = Vec.mk [main_reg, String main_reg] main_reg;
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

    let count = args.size ();

    if count < 2 {
      print [String Static] "expected subcommand, e.g., 'parse', 'cc', 'build', 'test', 'query'";
      return 1;
    }

    let command = args.get 1;

    if command == "cc" {
      let subArgs = getSubArgs (main_reg, &args, 2);
      let t0 = monotonic_now_ns ();
      let cc_rc: i32 = region session_reg : Global {
        let session = mk_session_querier session_reg;
        let (cc_code, cc_out) = typechecker_run (&session, &subArgs);
        print [String session_reg] cc_out;
        i64_to_i32 cc_code
      };
      let t1 = monotonic_now_ns ();
      if showStats {
        let ms = (t1 - t0) / 1000000;
        let sb = StringBuilder.mk main_reg;
        format (&sb, "PHASE cc ms={ms}");
        eprint [String main_reg] (sb.freeze ());
      }
      cc_rc
    } else if command == "build" {
      if count < 3 {
        print [String Static] "usage: bpl build [--codegen-only] [--stats] [--san] <module>";
        1
      } else {
        let buildTarget = args.get 2;
        let err = build (main_reg, buildTarget, codegenOnly, showStats, san);
        i64_to_i32 err
      }
    } else if command == "test" {
      cmd_test (main_reg, &args, &passArgs, showStats, san)
    } else if command == "query" {
      if count < 3 {
        print [String Static] "usage: bpl query <input>";
        1
      } else {
        let input = args.get 2;
        let is_file = exists input || input.starts_with "./" || input.ends_with ".bpl";
        region qreg : Global {
          if is_file {
            match comp_query_source_file (qreg, input) {
              ok res => { print_query_result &res; 0 },
              err e => { eprint [String qreg] e; 1 }
            }
          } else {
            let session = mk_session_querier qreg;
            let mid: ModuleID qreg = struct { name = input.clone_into qreg, pos = Pos.empty () };
            match session.query_module &mid {
              ok res => { print_query_result &res; 0 },
              err e => { eprint [String qreg] e; 1 }
            }
          }
        }
      }
    } else if command == "parse" {
      let subArgs = getSubArgs (main_reg, &args, 2);
      let (parse_code, parse_out) = bapel_parser::run (main_reg, &subArgs);
      print [String main_reg] parse_out;
      i64_to_i32 parse_code
    } else {
      print [String main_reg] (concat2 (main_reg, "unknown command: ", command));
      1
    }
  };
  if showStats {
    region_stats_dump ();
  }
  rc
}
