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



type BazelTarget = struct {
  kind: stl::string,
  name: stl::string,
  srcs: stl::vector stl::string,
  hdrs: stl::vector stl::string,
  deps: stl::vector stl::string
}




fn copyFile(src: &stl::string, dst: &stl::string) -> bool {
  let dstDir: stl::string = fs::parent_path (*dst);
  if !fs::create_directories dstDir {
     return false
  }
  fs::remove (*dst);
  fs::copy (*src, *dst)
}

fn execInDir(cmd: &stl::string, args: &stl::vector stl::string, dir: &stl::string) -> (i64, stl::string) {
  let origPath: stl::string = fs::current_path ();
  if !fs::set_current_path (*dir) {
     let res: (i64, stl::string) = (-1, "chdir failed".to_string);
     return res
  }
  let res: (i64, stl::string) = os::exec (*cmd, *args);
  if !fs::set_current_path origPath {
     core::print [stl::string] "Warning: failed to restore CWD".to_string;
     ()
  }
  res
}

fn replaceSeparator(s: stl::string, from: &stl::string, to: &stl::string) -> stl::string {
  let pos: i64 = s.find (from, 0);
  let from_len: i64 = from.size;
  let to_len: i64 = to.size;
  
  for pos != -1 {
    s <- s.replace (pos, from_len, to);
    pos <- pos + to_len;
    pos <- s.find (from, pos);
  };
  s
}

fn vecContains(v: &stl::vector stl::string, s: &stl::string, index: i64) -> bool {
  if index >= v.size {
     return false
  }
  if v.get index == *s {
     return true
  }
  vecContains (v, s, index + 1)
}

fn appendVectors(dst: &stl::vector stl::string, src: &stl::vector stl::string, index: i64) -> () {
  if index >= src.size {
     return ()
  }
  dst.push_back (src.get index);
  appendVectors (dst, src, index + 1)
}

fn buildImpls(
    implFiles: &stl::vector stl::string,
    moduleID: &stl::string,
    baseFileDir: &stl::string,
    index: i64,
    srcs: &stl::vector stl::string,
    hdrs: &stl::vector stl::string) -> i64 {
  
  if index >= implFiles.size {
     return 0
  }
  let implFile: stl::string = implFiles.get index;
  let fullImplPath: stl::string = if stl::string::starts_with (&implFile, &"../".to_string) {
     implFile.substr (3, implFile.size () - 3)
  } else if fs::exists implFile {
     implFile
  } else {
     fs::join (*baseFileDir, implFile)
  };
  let ext: stl::string = fs::extension implFile;
  
  if ext == ".bpl".to_string {
     ()
  } else {
     let dst: stl::string = fs::join ("out".to_string, fullImplPath);
     if !copyFile (&fullImplPath, &dst) {
        core::print [stl::string] (("Failed to copy impl: ".to_string).concat &fullImplPath);
        return 1
     }
     
     if ext == ".cc".to_string {
        srcs.push_back fullImplPath;
        ()
     } else if ext == ".cpp".to_string {
        srcs.push_back fullImplPath;
        ()
     } else if ext == ".h".to_string {
        hdrs.push_back fullImplPath;
        ()
     }
  }
  
  buildImpls (implFiles, moduleID, baseFileDir, index + 1, srcs, hdrs)
}

fn buildImports ['s: Region](
    session: &CompQuerier 's,
    importModules: &stl::vector stl::string,
    builtModules: &stl::vector stl::string,
    deps: &stl::vector stl::string,
    index: i64,
    targets: &stl::vector BazelTarget) -> i64 {
  
  if index >= importModules.size {
     return 0
  }
  let imp: stl::string = importModules.get index;
  let err: i64 = buildModule (session, &imp, builtModules, false, targets);
  if err != 0 {
     return err
  }
  
  let dot: stl::string = ".".to_string;
  let slash: stl::string = "/".to_string;
  let under: stl::string = "_".to_string;
  let tempName: stl::string = replaceSeparator (imp, &dot, &under);
  let sanitized: stl::string = replaceSeparator (tempName, &slash, &under);
  let depTarget: stl::string = (":".to_string).concat &sanitized;
  deps.push_back depTarget;
  
  buildImports (session, importModules, builtModules, deps, index + 1, targets)
}

fn buildModule ['s: Region](
    session: &CompQuerier 's,
    moduleID: &stl::string,
    builtModules: &stl::vector stl::string,
    isRoot: bool,
    targets: &stl::vector BazelTarget) -> i64 {
  if vecContains (builtModules, moduleID, 0) {
     return 0
  }
  
  let mid: ModuleID 's = struct { name = String::from_view (session.reg, moduleID.view ()), pos = Pos::empty () };
  let baseFn = session.finder.base_source_filename (session.reg, &mid);
  let baseFile: stl::string = stl::string::from_view baseFn.value;
  if !fs::exists baseFile {
     core::print [stl::string] (("File not found: ".to_string).concat &baseFile);
     return 1
  }
  let baseFileDir: stl::string = fs::parent_path baseFile;

  let opts: TypecheckOptions = struct {
    skip_default_context = false,
    skip_term_typechecker = false,
    skip_undefined_term_checks = false
  };
  let typed = match comp_typecheck_module_from_file (session, opts, baseFile.view ()) {
    ok m => m,
    err e => {
      let msg = stl::string::from_view "Typecheck error in ";
      msg.append (baseFile.view ());
      msg.append ":\n";
      msg.append (e.view ());
      msg.append "\n";
      core::eprint [stl::string] msg;
      return 1;
    }
  };

  let importsList: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let imn = typed.mod_imports.size ();
  let imi = 0;
  for imi < imn {
    let imp = typed.mod_imports.get imi;
    importsList.push_back (stl::string::from_view imp.module_id.name);
    imi <- imi + 1;
  }
  let implsList: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let inn = typed.mod_impls.size ();
  let ini = 0;
  for ini < inn {
    let im = typed.mod_impls.get ini;
    implsList.push_back (stl::string::from_view im.relative_filename.value);
    ini <- ini + 1;
  }
  
  let deps: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let err: i64 = buildImports (session, &importsList, builtModules, &deps, 0, targets);
  if err != 0 {
     return err
  }
  
  let dot: stl::string = ".".to_string;
  let slash: stl::string = "/".to_string;
  let under: stl::string = "_".to_string;
  let baseOutputBasename: stl::string = replaceSeparator (*moduleID, &dot, &slash);

  let outPath: stl::string = fs::join ("out".to_string, baseOutputBasename);
  let outHeader: stl::string = outPath.concat &".h".to_string;
  
  if !fs::create_directories (fs::parent_path outHeader) {
     core::print [stl::string] (("Failed to create directory: ".to_string).concat &(fs::parent_path outHeader));
     return 1
  }
  let ccRes: i64 = compile_typed_module (session.reg, &typed, outPath);
   if ccRes != 0 {
      core::print [stl::string] (("Failed to compile: ".to_string).concat &baseFile);
      return ccRes
   }
  
  let srcs: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let hdrs: stl::vector stl::string = stl::vector::mk [stl::string] ();
  
  srcs.push_back (baseOutputBasename.concat &".cc".to_string);
  hdrs.push_back (baseOutputBasename.concat &".h".to_string);
  hdrs.push_back (baseOutputBasename.concat &"_private.h".to_string);
  
  let err2: i64 = buildImpls (&implsList, moduleID, &baseFileDir, 0, &srcs, &hdrs);
  if err2 != 0 {
     return err2
  }
  
  let tempName: stl::string = replaceSeparator (*moduleID, &dot, &under);
  let targetName: stl::string = replaceSeparator (tempName, &slash, &under);
  if isRoot {
     appendVectors (&srcs, &hdrs, 0);
     let emptyHdrs: stl::vector stl::string = stl::vector::mk [stl::string] ();
     let target: BazelTarget = struct {
        kind = "cc_binary".to_string,
        name = targetName,
        srcs = srcs,
        hdrs = emptyHdrs,
        deps = deps
     };
     targets.push_back target;
     ()
  } else {
     let target: BazelTarget = struct {
        kind = "cc_library".to_string,
        name = targetName,
        srcs = srcs,
        hdrs = hdrs,
        deps = deps
     };
     targets.push_back target;
     ()
  }
  
  builtModules.push_back (*moduleID);
  0
}

fn writeVector(f: & Ofstream, label: &stl::string, v: &stl::vector stl::string) -> () {
  if v.size == 0 {
     return ()
  }
  f.write (*label);
  f.write " = [\n".to_string;
  writeVectorElems (f, v, 0);
  f.write "    ],\n".to_string;
  ()
}

fn writeVectorElems(f: & Ofstream, v: &stl::vector stl::string, index: i64) -> () {
  if index >= v.size {
     return ()
  }
  f.write "        \"".to_string;
  f.write (v.get index);
  f.write "\",\n".to_string;
  writeVectorElems (f, v, index + 1)
}

fn writeTargets(f: & Ofstream, targets: &stl::vector BazelTarget, index: i64) -> () {
  if index >= targets.size {
     return ()
  }
  let target: BazelTarget = targets.get index;
  f.write target.kind;
  f.write "(\n".to_string;
  
  f.write "    name = \"".to_string;
  f.write target.name;
  f.write "\",\n".to_string;
  
  let srcs: stl::vector stl::string = target.srcs;
  let srcsLabel: stl::string = "    srcs".to_string;
  writeVector (f, &srcsLabel, &srcs);
  let hdrs: stl::vector stl::string = target.hdrs;
  let hdrsLabel: stl::string = "    hdrs".to_string;
  writeVector (f, &hdrsLabel, &hdrs);
  
  f.write "    copts = [\n".to_string;
  f.write "        \"-std=c++20\",\n".to_string;
  f.write "        \"-O3\",\n".to_string;
  f.write "        \"-Xassembler\",\n".to_string;
  f.write "        \"--gsframe=no\",\n".to_string;
  f.write "        \"-I/usr/include/antlr4-runtime\",\n".to_string;
  f.write "    ],\n".to_string;
  f.write "    linkopts = [\n".to_string;
  f.write "        \"-lantlr4-runtime\",\n".to_string;
  f.write "    ],\n".to_string;
  
  let deps: stl::vector stl::string = target.deps;
  let depsLabel: stl::string = "    deps".to_string;
  writeVector (f, &depsLabel, &deps);
  
  f.write ")\n\n".to_string;
  
  writeTargets (f, targets, index + 1)
}

fn writeBuildFile(targets: &stl::vector BazelTarget) -> bool {
  let f: Ofstream = Ofstream::open &"out/BUILD".to_string;
  if !f.is_open {
     return false
  }
  f.write "load(\"@rules_cc//cc:defs.bzl\", \"cc_binary\", \"cc_library\")\n\n".to_string;
  writeTargets (&f, targets, 0);
  f.close;
  true
}

fn ensureWorkspaceSetup() -> bool {
  if !fs::create_directories "out".to_string {
     return false
  }
  
  let ws: Ofstream = Ofstream::open &"out/WORKSPACE".to_string;
  if !ws.is_open {
     return false
  }
  ws.write "workspace(name = \"bapel_out\")\n".to_string;
  ws.close;

  let mod: Ofstream = Ofstream::open &"out/MODULE.bazel".to_string;
  if !mod.is_open {
     return false
  }
  mod.write "module(name = \"bapel_out\")\n".to_string;
  mod.write "bazel_dep(name = \"rules_cc\", version = \"0.2.17\")\n".to_string;
  mod.close;

  let rc: Ofstream = Ofstream::open &"out/.bazelrc".to_string;
  if !rc.is_open {
     return false
  }
  rc.write "build --cxxopt=-I/usr/include/antlr4-runtime --linkopt=-lantlr4-runtime\n".to_string;
  rc.close;

  true
}

fn build(moduleID: &stl::string) -> i64 {
  if !ensureWorkspaceSetup () {
     core::print [stl::string] "Failed to setup workspace".to_string;
     return 1
  }
  
  let builtModules: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let targets: stl::vector BazelTarget = stl::vector::mk [BazelTarget] ();
  let err: i64 = region session_reg : Global {
    let session = mk_session_querier session_reg;
    buildModule (&session, moduleID, &builtModules, true, &targets)
  };
  if err != 0 {
     return err
  }
  
  if !writeBuildFile (&targets) {
     core::print [stl::string] "Failed to write BUILD file".to_string;
     return 1
  }
  
  let dot: stl::string = ".".to_string;
  let slash: stl::string = "/".to_string;
  let under: stl::string = "_".to_string;
  let tempName: stl::string = replaceSeparator (*moduleID, &dot, &under);
  let targetName: stl::string = replaceSeparator (tempName, &slash, &under);
  
  // Safe construction of "//:" to avoid parser comment bugs
  let slash2: stl::string = "/".to_string;
  let doubleSlash: stl::string = slash2.concat &slash2;
  let bazelTarget: stl::string = (doubleSlash.concat &":".to_string).concat &targetName;
  
  let bazelArgs: stl::vector stl::string = stl::vector::mk [stl::string] ();
  bazelArgs.push_back "build".to_string;
  bazelArgs.push_back bazelTarget;
  
  let bazelCmd: stl::string = "bazel".to_string;
  let outDir: stl::string = "out".to_string;
  let bazelRes: (i64, stl::string) = execInDir (&bazelCmd, &bazelArgs, &outDir);
  if bazelRes.0 != 0 {
     core::print [stl::string] "Bazel build failed".to_string;
     core::print [stl::string] bazelRes.1;
     return bazelRes.0
  }
  
  let bazelBinPath: stl::string = fs::join (fs::join ("out".to_string, "bazel-bin".to_string), targetName);
  let outputPath: stl::string = fs::join ("out".to_string, *moduleID);
  
  if !copyFile (&bazelBinPath, &outputPath) {
     core::print [stl::string] "Failed to copy built binary".to_string;
     return 1
  }
  
  0
}

fn getSubArgs(args: &stl::vector stl::string, start: i64) -> stl::vector stl::string {
  let sub: stl::vector stl::string = stl::vector::mk [stl::string] ();
  sliceArgs (args, start, &sub);
  sub
}

fn sliceArgs(args: &stl::vector stl::string, index: i64, dst: &stl::vector stl::string) -> () {
  if index >= args.size {
     return ()
  }
  dst.push_back (args.get index);
  sliceArgs (args, index + 1, dst)
}

pub fn main(argc: args::Argc, argv: args::Argv) -> i32 {
  args::init (argc, argv);
  let args: stl::vector stl::string = args::get_args ();
  let count: i64 = args.size;
  
  if count < 2 {
     core::print [stl::string] "expected subcommand, e.g., 'parse', 'cc', 'build', 'query'".to_string;
     return 1
  }
  
  let command: stl::string = args.get 1;
  
  if command == "cc".to_string {
     let subArgs: stl::vector stl::string = getSubArgs (&args, 2);
     let res: (i64, stl::string) = region session_reg : Global {
       let session = mk_session_querier session_reg;
       typechecker_run (&session, subArgs)
     };
     core::print [stl::string] res.1;
     return core::i64_to_i32 res.0
  }
  
  if command == "build".to_string {
     if count < 3 {
        core::print [stl::string] "usage: bpl build <module>".to_string;
        return 1
     }
     let buildTarget: stl::string = args.get 2;
     let err: i64 = build (&buildTarget);
     return core::i64_to_i32 err
  }
  
  if command == "query".to_string {
     if count < 3 {
        core::print [stl::string] "usage: bpl query <input>".to_string;
        return 1
     }
     let input: stl::string = args.get 2;
     let iv = input.view ();
     let is_file = fs::exists input || iv.starts_with "./" || iv.ends_with ".bpl";
     let rc: i32 = region qreg : Global {
       if is_file {
         match comp_query_source_file (qreg, iv) {
           ok res => { print_query_result (&res); 0 },
           err e => { core::eprint [stl::string] (stl::string::from_view (e.view ())); 1 }
         }
       } else {
         let session = mk_session_querier qreg;
         let mid: ModuleID qreg = struct { name = String::from_view (qreg, input.view ()), pos = Pos::empty () };
         match session.query_module (&mid) {
           ok res => { print_query_result (&res); 0 },
           err e => { core::eprint [stl::string] (stl::string::from_view (e.view ())); 1 }
         }
       }
     };
     return rc
  }
  
  if command == "parse".to_string {
     let subArgs: stl::vector stl::string = getSubArgs (&args, 2);
     let res: (i64, stl::string) = bapel_parser::run subArgs;
     core::print [stl::string] res.1;
     return core::i64_to_i32 res.0
  }
  
  core::print [stl::string] (("unknown command: ".to_string).concat &command);
  1
}
