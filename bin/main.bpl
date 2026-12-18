module bin.main

imports {
  bapel.args
  bapel.collections
  bapel.compiler.codegen.cpp
  bapel.compiler.comp
  bapel.compiler.ir
  bapel.compiler.parser
  bapel.compiler.ts
  bapel.core
  bapel.fs
  bapel.os
  bapel.region
}

impls {
  "codegen.bpl"
}

type BazelTarget ['r: Region] = struct {
  kind: String 'r,
  name: String 'r,
  srcs: Vec 'r (String 'r),
  hdrs: Vec 'r (String 'r),
  deps: Vec 'r (String 'r)
}

fn concat2 ['r: Region, 'a: Region, 'b: Region](reg: RegionHandle 'r, a: String 'a, b: String 'b) -> String 'r {
  let sb = StringBuilder::mk reg;
  sb.append a;
  sb.append b;
  sb.freeze ()
}

fn copyFile ['a: Region, 'b: Region](src: String 'a, dst: String 'b) -> bool {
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

fn replaceChar ['r: Region, 's: Region](reg: RegionHandle 'r, s: String 's, from: i8, to: i8) -> String 'r {
  let sb = StringBuilder::mk reg;
  let n = s.size ();
  let i = 0;
  for i < n {
    let c = s.at i;
    if c == from {
      sb.append_char to;
    } else {
      sb.append_char c;
    }
    i <- i + 1;
  }
  sb.freeze ()
}

fn sanitizeTargetName ['r: Region, 's: Region](reg: RegionHandle 'r, s: String 's) -> String 'r {
  let sb = StringBuilder::mk reg;
  let n = s.size ();
  let i = 0;
  for i < n {
    let c = s.at i;
    if c == '.' || c == '/' {
      sb.append_char '_';
    } else {
      sb.append_char c;
    }
    i <- i + 1;
  }
  sb.freeze ()
}

fn vecContains ['r: Region, 's: Region](v: &Vec 'r (String 'r), s: String 's) -> bool {
  let n = v.size ();
  let i = 0;
  for i < n {
    if String::eq (v.get i, s) {
      return true;
    }
    i <- i + 1;
  }
  false
}

fn appendVectors ['r: Region](dst: &Vec 'r (String 'r), src: &Vec 'r (String 'r)) -> () {
  let n = src.size ();
  let i = 0;
  for i < n {
    dst.push (src.get i);
    i <- i + 1;
  }
  ()
}

fn buildImpls ['r: Region, 'a: Region](
  reg: RegionHandle 'r,
  implFiles: &Vec 'a (String 'a),
  baseFileDir: String 'r,
  srcs: &Vec 'r (String 'r),
  hdrs: &Vec 'r (String 'r)
) -> i64 {
  let n = implFiles.size ();
  let i = 0;
  for i < n {
    let implFile = implFiles.get i;
    let fullImplPath: String 'r = if implFile.starts_with "../" {
      String::from_view (reg, implFile.substr (3, implFile.size () - 3))
    } else if exists implFile {
      String::from_view (reg, implFile)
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
    i <- i + 1;
  }
  0
}

fn buildImports ['r: Region, 's: Region](
  reg: RegionHandle 'r,
  session: &CompQuerier 's,
  importModules: &Vec 'r (String 'r),
  builtModules: &Vec 'r (String 'r),
  deps: &Vec 'r (String 'r),
  targets: &Vec 'r (BazelTarget 'r)
) -> i64 {
  let n = importModules.size ();
  let i = 0;
  for i < n {
    let imp = importModules.get i;
    let err = buildModule (reg, session, imp, builtModules, false, targets);
    if err != 0 {
      return err;
    }
    let sanitized = sanitizeTargetName (reg, imp);
    deps.push (concat2 (reg, ":", sanitized));
    i <- i + 1;
  }
  0
}

fn buildModule ['r: Region, 's: Region](
  reg: RegionHandle 'r,
  session: &CompQuerier 's,
  moduleID: String 'r,
  builtModules: &Vec 'r (String 'r),
  isRoot: bool,
  targets: &Vec 'r (BazelTarget 'r)
) -> i64 {
  if vecContains (builtModules, moduleID) {
    return 0;
  }

  let mid: ModuleID 's = struct { name = String::from_view (session.reg, moduleID), pos = Pos::empty () };
  let baseFn = session.finder.base_source_filename (session.reg, &mid);
  let baseFile = String::from_view (reg, baseFn.value);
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

  let importsList = Vec::mk ['r, String 'r] reg;
  let implsList = Vec::mk ['r, String 'r] reg;
  let opts: TypecheckOptions = struct {
    skip_default_context = false,
    skip_term_typechecker = false,
    skip_undefined_term_checks = false
  };
  let ccRes: i64 = region mod_reg : Global {
    match comp_typecheck_module_from_file_in (mod_reg, session, opts, baseFile) {
      ok typed => {
        let imn = typed.mod_imports.size ();
        let imi = 0;
        for imi < imn {
          let imp = typed.mod_imports.get imi;
          importsList.push (String::from_view (reg, imp.module_id.name));
          imi <- imi + 1;
        }
        let inn = typed.mod_impls.size ();
        let ini = 0;
        for ini < inn {
          let im = typed.mod_impls.get ini;
          implsList.push (String::from_view (reg, im.relative_filename.value));
          ini <- ini + 1;
        }
        let res = compile_typed_module (mod_reg, &typed, outPath);
        if res != 0 {
          print [String 'r] (concat2 (reg, "Failed to compile: ", baseFile));
        };
        res
      },
      err e => {
        let sb = StringBuilder::mk reg;
        sb.append "Typecheck error in ";
        sb.append baseFile;
        sb.append ":\n";
        sb.append e;
        sb.append "\n";
        eprint [String 'r] (sb.freeze ());
        1
      }
    }
  };
  if ccRes != 0 {
    return ccRes;
  }

  let deps = Vec::mk ['r, String 'r] reg;
  let err = buildImports (reg, session, &importsList, builtModules, &deps, targets);
  if err != 0 {
    return err;
  }

  let srcs = Vec::mk ['r, String 'r] reg;
  let hdrs = Vec::mk ['r, String 'r] reg;
  srcs.push (concat2 (reg, baseOutputBasename, ".cc"));
  hdrs.push (concat2 (reg, baseOutputBasename, ".h"));
  hdrs.push (concat2 (reg, baseOutputBasename, "_private.h"));

  let err2 = buildImpls (reg, &implsList, baseFileDir, &srcs, &hdrs);
  if err2 != 0 {
    return err2;
  }

  let targetName = sanitizeTargetName (reg, moduleID);
  if isRoot {
    appendVectors (&srcs, &hdrs);
    let emptyHdrs = Vec::mk ['r, String 'r] reg;
    let target: BazelTarget 'r = struct {
      kind = "cc_binary",
      name = targetName,
      srcs = srcs,
      hdrs = emptyHdrs,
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
      deps = deps
    };
    targets.push target;
    ()
  }

  builtModules.push moduleID;
  0
}

fn writeVector ['r: Region, 'l: Region](sb: &StringBuilder 'r, label: String 'l, v: &Vec 'r (String 'r)) -> () {
  let n = v.size ();
  if n == 0 {
    return ();
  }
  sb.append label;
  sb.append " = [\n";
  let i = 0;
  for i < n {
    sb.append "        \"";
    sb.append (v.get i);
    sb.append "\",\n";
    i <- i + 1;
  }
  sb.append "    ],\n";
  ()
}

fn writeBuildFile ['r: Region](reg: RegionHandle 'r, targets: &Vec 'r (BazelTarget 'r)) -> bool {
  let sb = StringBuilder::mk reg;
  sb.append "load(\"@rules_cc//cc:defs.bzl\", \"cc_binary\", \"cc_library\")\n\n";
  let n = targets.size ();
  let i = 0;
  for i < n {
    let target = targets.get i;
    sb.append target.kind;
    sb.append "(\n";
    sb.append "    name = \"";
    sb.append target.name;
    sb.append "\",\n";
    writeVector (&sb, "    srcs", &(target.srcs));
    writeVector (&sb, "    hdrs", &(target.hdrs));
    sb.append "    copts = [\n";
    sb.append "        \"-std=c++20\",\n";
    sb.append "        \"-O3\",\n";
    sb.append "        \"-I/usr/include/antlr4-runtime\",\n";
    sb.append "    ],\n";
    sb.append "    linkopts = [\n";
    sb.append "        \"-lantlr4-runtime\",\n";
    sb.append "    ],\n";
    writeVector (&sb, "    deps", &(target.deps));
    sb.append ")\n\n";
    i <- i + 1;
  }
  write_file ("out/BUILD", sb.freeze ())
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
  if !write_file ("out/.bazelrc", "build --repo_env=CC=clang --repo_env=CXX=clang++ --cxxopt=-I/usr/include/antlr4-runtime --linkopt=-lantlr4-runtime\n") {
    return false;
  }
  true
}

fn build ['r: Region](reg: RegionHandle 'r, moduleID: String 'r, codegenOnly: bool, showStats: bool) -> i64 {
  if !ensureWorkspaceSetup () {
    print [String Static] "Failed to setup workspace";
    return 1;
  }

  let t0 = monotonic_now_ns ();
  let builtModules = Vec::mk ['r, String 'r] reg;
  let targets = Vec::mk ['r, BazelTarget 'r] reg;
  let err: i64 = region session_reg : Global {
    let session = mk_session_querier session_reg;
    buildModule (reg, &session, moduleID, &builtModules, true, &targets)
  };
  let t1 = monotonic_now_ns ();
  if showStats {
    let ms = (t1 - t0) / 1000000;
    let sb = StringBuilder::mk reg;
    sb.append "PHASE compile_and_codegen ms=";
    sb.append (i64_to_string (reg, ms));
    eprint [String 'r] (sb.freeze ());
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
  let sb = StringBuilder::mk reg;
  sb.append "/";
  sb.append "/:";
  sb.append targetName;
  let bazelTarget = sb.freeze ();

  let bazelArgs = Vec::mk ['r, String 'r] reg;
  bazelArgs.push "build";
  bazelArgs.push bazelTarget;

  let t2 = monotonic_now_ns ();
  let bazelRes = execInDir (reg, "bazel", &bazelArgs, "out");
  let t3 = monotonic_now_ns ();
  if showStats {
    let ms = (t3 - t2) / 1000000;
    let sb2 = StringBuilder::mk reg;
    sb2.append "PHASE bazel ms=";
    sb2.append (i64_to_string (reg, ms));
    eprint [String 'r] (sb2.freeze ());
  }
  if bazelRes.0 != 0 {
    print [String Static] "Bazel build failed";
    print [String 'r] bazelRes.1;
    return bazelRes.0;
  }

  let bazelBinPath = join (reg, join (reg, "out", "bazel-bin"), targetName);
  let outputPath = join (reg, "out", moduleID);

  if !copyFile (bazelBinPath, outputPath) {
    print [String Static] "Failed to copy built binary";
    return 1;
  }

  0
}

fn getSubArgs ['r: Region](reg: RegionHandle 'r, args: &Vec 'r (String 'r), start: i64) -> Vec 'r (String 'r) {
  let sub = Vec::mk ['r, String 'r] reg;
  let n = args.size ();
  let i = start;
  for i < n {
    sub.push (args.get i);
    i <- i + 1;
  }
  sub
}

pub fn main(argc: Argc, argv: Argv) -> i32 {
  init (argc, argv);
  let showStats = false;
  let rc: i32 = region main_reg : Global {
    let rawArgs = get_args main_reg;
    let args = Vec::mk [main_reg, String main_reg] main_reg;
    let codegenOnly = false;
    let rawCount = rawArgs.size ();
    let i = 0;
    for i < rawCount {
      let a = rawArgs.get i;
      if i > 0 && a == "--stats" {
        showStats <- true;
        region_stats_enable ();
      } else if i > 0 && a == "--codegen-only" {
        codegenOnly <- true;
      } else {
        args.push a;
        ()
      };
      i <- i + 1;
    }

    let count = args.size ();

    if count < 2 {
      print [String Static] "expected subcommand, e.g., 'parse', 'cc', 'build', 'query'";
      return 1;
    }

    let command = args.get 1;

    if command == "cc" {
      let subArgs = getSubArgs (main_reg, &args, 2);
      let t0 = monotonic_now_ns ();
      let cc_rc: i32 = region session_reg : Global {
        let session = mk_session_querier session_reg;
        let res = typechecker_run (&session, &subArgs);
        print [String session_reg] res.1;
        i64_to_i32 res.0
      };
      let t1 = monotonic_now_ns ();
      if showStats {
        let ms = (t1 - t0) / 1000000;
        let sb = StringBuilder::mk main_reg;
        sb.append "PHASE cc ms=";
        sb.append (i64_to_string (main_reg, ms));
        eprint [String main_reg] (sb.freeze ());
      }
      cc_rc
    } else if command == "build" {
      if count < 3 {
        print [String Static] "usage: bpl build [--codegen-only] [--stats] <module>";
        1
      } else {
        let buildTarget = args.get 2;
        let err = build (main_reg, buildTarget, codegenOnly, showStats);
        i64_to_i32 err
      }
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
              ok res => { print_query_result (&res); 0 },
              err e => { eprint [String qreg] e; 1 }
            }
          } else {
            let session = mk_session_querier qreg;
            let mid: ModuleID qreg = struct { name = String::from_view (qreg, input), pos = Pos::empty () };
            match session.query_module (&mid) {
              ok res => { print_query_result (&res); 0 },
              err e => { eprint [String qreg] e; 1 }
            }
          }
        }
      }
    } else if command == "parse" {
      let subArgs = getSubArgs (main_reg, &args, 2);
      let res = bapel_parser::run (main_reg, &subArgs);
      print [String main_reg] res.1;
      i64_to_i32 res.0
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
