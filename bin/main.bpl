module bin.main

imports {
  bapel.args
  bapel.compiler.codegen.cpp
  bapel.compiler.comp
  bapel.compiler.ir
  bapel.compiler.parser
  bapel.compiler.ts
  bapel.core
  bapel.os
  bapel.region
  bapel.stl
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
    let dstDir = fs::parent_path (tmp, dst);
    if !fs::create_directories dstDir {
      false
    } else {
      fs::remove dst;
      fs::copy (src, dst)
    }
  }
}

fn execInDir ['r: Region, 'c: Region, 'a: Region, 'd: Region](
  reg: RegionHandle 'r,
  cmd: String 'c,
  args: &Vec 'a (String 'a),
  dir: String 'd
) -> (i64, String 'r) {
  let origPath = fs::current_path reg;
  if !fs::set_current_path dir {
    let msg: String 'r = "chdir failed";
    return (-1, msg);
  }
  let res = os::exec (reg, cmd, args);
  if !fs::set_current_path origPath {
    core::print [String Static] "Warning: failed to restore CWD";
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
    } else if fs::exists implFile {
      String::from_view (reg, implFile)
    } else {
      fs::join (reg, baseFileDir, implFile)
    };
    let ext = fs::extension (reg, implFile);
    if ext != ".bpl" {
      let dst = fs::join (reg, "out", fullImplPath);
      if !copyFile (fullImplPath, dst) {
        core::print [String 'r] (concat2 (reg, "Failed to copy impl: ", fullImplPath));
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
  if !fs::exists baseFile {
    core::print [String 'r] (concat2 (reg, "File not found: ", baseFile));
    return 1;
  }
  let baseFileDir = fs::parent_path (reg, baseFile);

  let opts: TypecheckOptions = struct {
    skip_default_context = false,
    skip_term_typechecker = false,
    skip_undefined_term_checks = false
  };
  let typed = match comp_typecheck_module_from_file (session, opts, baseFile) {
    ok m => m,
    err e => {
      let sb = StringBuilder::mk reg;
      sb.append "Typecheck error in ";
      sb.append baseFile;
      sb.append ":\n";
      sb.append e;
      sb.append "\n";
      core::eprint [String 'r] (sb.freeze ());
      return 1;
    }
  };

  let importsList = Vec::mk ['r, String 'r] reg;
  let imn = typed.mod_imports.size ();
  let imi = 0;
  for imi < imn {
    let imp = typed.mod_imports.get imi;
    importsList.push (String::from_view (reg, imp.module_id.name));
    imi <- imi + 1;
  }
  let implsList = Vec::mk ['r, String 'r] reg;
  let inn = typed.mod_impls.size ();
  let ini = 0;
  for ini < inn {
    let im = typed.mod_impls.get ini;
    implsList.push (String::from_view (reg, im.relative_filename.value));
    ini <- ini + 1;
  }

  let deps = Vec::mk ['r, String 'r] reg;
  let err = buildImports (reg, session, &importsList, builtModules, &deps, targets);
  if err != 0 {
    return err;
  }

  let baseOutputBasename = replaceChar (reg, moduleID, '.', '/');
  let outPath = fs::join (reg, "out", baseOutputBasename);
  let outHeader = concat2 (reg, outPath, ".h");
  let outDir = fs::parent_path (reg, outHeader);
  if !fs::create_directories outDir {
    core::print [String 'r] (concat2 (reg, "Failed to create directory: ", outDir));
    return 1;
  }
  let ccRes = compile_typed_module (session.reg, &typed, outPath);
  if ccRes != 0 {
    core::print [String 'r] (concat2 (reg, "Failed to compile: ", baseFile));
    return ccRes;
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
    sb.append "        \"-Xassembler\",\n";
    sb.append "        \"--gsframe=no\",\n";
    sb.append "        \"-I/usr/include/antlr4-runtime\",\n";
    sb.append "    ],\n";
    sb.append "    linkopts = [\n";
    sb.append "        \"-lantlr4-runtime\",\n";
    sb.append "    ],\n";
    writeVector (&sb, "    deps", &(target.deps));
    sb.append ")\n\n";
    i <- i + 1;
  }
  fs::write_file ("out/BUILD", sb.freeze ())
}

fn ensureWorkspaceSetup() -> bool {
  if !fs::create_directories "out" {
    return false;
  }
  if !fs::write_file ("out/WORKSPACE", "workspace(name = \"bapel_out\")\n") {
    return false;
  }
  if !fs::write_file ("out/MODULE.bazel", "module(name = \"bapel_out\")\nbazel_dep(name = \"rules_cc\", version = \"0.2.17\")\n") {
    return false;
  }
  if !fs::write_file ("out/.bazelrc", "build --cxxopt=-I/usr/include/antlr4-runtime --linkopt=-lantlr4-runtime\n") {
    return false;
  }
  true
}

fn build ['r: Region](reg: RegionHandle 'r, moduleID: String 'r) -> i64 {
  if !ensureWorkspaceSetup () {
    core::print [String Static] "Failed to setup workspace";
    return 1;
  }

  let builtModules = Vec::mk ['r, String 'r] reg;
  let targets = Vec::mk ['r, BazelTarget 'r] reg;
  let err: i64 = region session_reg : Global {
    let session = mk_session_querier session_reg;
    buildModule (reg, &session, moduleID, &builtModules, true, &targets)
  };
  if err != 0 {
    return err;
  }

  if !writeBuildFile (reg, &targets) {
    core::print [String Static] "Failed to write BUILD file";
    return 1;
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

  let bazelRes = execInDir (reg, "bazel", &bazelArgs, "out");
  if bazelRes.0 != 0 {
    core::print [String Static] "Bazel build failed";
    core::print [String 'r] bazelRes.1;
    return bazelRes.0;
  }

  let bazelBinPath = fs::join (reg, fs::join (reg, "out", "bazel-bin"), targetName);
  let outputPath = fs::join (reg, "out", moduleID);

  if !copyFile (bazelBinPath, outputPath) {
    core::print [String Static] "Failed to copy built binary";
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

pub fn main(argc: args::Argc, argv: args::Argv) -> i32 {
  args::init (argc, argv);
  region main_reg : Global {
    let args = args::get_args main_reg;
    let count = args.size ();

    if count < 2 {
      core::print [String Static] "expected subcommand, e.g., 'parse', 'cc', 'build', 'query'";
      return 1;
    }

    let command = args.get 1;

    if command == "cc" {
      let subArgs = getSubArgs (main_reg, &args, 2);
      let rc: i32 = region session_reg : Global {
        let session = mk_session_querier session_reg;
        let res = typechecker_run (&session, &subArgs);
        core::print [String session_reg] res.1;
        core::i64_to_i32 res.0
      };
      return rc;
    }

    if command == "build" {
      if count < 3 {
        core::print [String Static] "usage: bpl build <module>";
        return 1;
      }
      let buildTarget = args.get 2;
      let err = build (main_reg, buildTarget);
      return core::i64_to_i32 err;
    }

    if command == "query" {
      if count < 3 {
        core::print [String Static] "usage: bpl query <input>";
        return 1;
      }
      let input = args.get 2;
      let is_file = fs::exists input || input.starts_with "./" || input.ends_with ".bpl";
      let rc: i32 = region qreg : Global {
        if is_file {
          match comp_query_source_file (qreg, input) {
            ok res => { print_query_result (&res); 0 },
            err e => { core::eprint [String qreg] e; 1 }
          }
        } else {
          let session = mk_session_querier qreg;
          let mid: ModuleID qreg = struct { name = String::from_view (qreg, input), pos = Pos::empty () };
          match session.query_module (&mid) {
            ok res => { print_query_result (&res); 0 },
            err e => { core::eprint [String qreg] e; 1 }
          }
        }
      };
      return rc;
    }

    if command == "parse" {
      let subArgs = getSubArgs (main_reg, &args, 2);
      let res = bapel_parser::run (main_reg, &subArgs);
      core::print [String main_reg] res.1;
      return core::i64_to_i32 res.0;
    }

    core::print [String main_reg] (concat2 (main_reg, "unknown command: ", command));
    1
  }
}
