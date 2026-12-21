module tests.test_util

imports {
  bapel.args
  bapel.collections
  bapel.compiler.comp
  bapel.core
  bapel.format
  bapel.fs
  bapel.region
}

impls {
  "test_util_ffi.h"
}

extern {
  pub glob: forall ['r: Region, 'p: Region] (RegionHandle 'r, String 'p) -> Vec 'r (String 'r)
  pub clang_format: forall ['r: Region, 'f: Region, 'c: Region] (RegionHandle 'r, String 'f, String 'c) -> String 'r
  pub global_bytes_allocated: () -> i64
  pub run_cmd: forall ['r: Region, 'c: Region] (RegionHandle 'r, String 'c) -> (i64, String 'r)
  pub count_bpl_loc: forall ['d: Region] String 'd -> i64
}

pub fn has_regen_flag () -> bool {
  region tmp : Global {
    let args = get_args tmp;
    for a in args {
      if a == "-regen" || a == "--regen" {
        return true;
      };
    };
    false
  }
}

pub fn replace_extension ['r: Region, 'p: Region, 'e: Region](
  reg: RegionHandle 'r,
  path: String 'p,
  new_ext: String 'e
) -> String 'r {
  let n = path.size ();
  let dot_idx: i64 = -1;
  let i = n - 1;
  for i >= 0 {
    let ch = path.at i;
    if ch == '/' {
      break;
    };
    if ch == '.' {
      dot_idx <- i;
      break;
    };
    i <- i - 1;
  };
  let sb = StringBuilder.mk reg;
  if dot_idx >= 0 {
    sb.append (path.substr (0, dot_idx));
  } else {
    sb.append path;
  };
  sb.append new_ext;
  sb.freeze ()
}

pub fn replace_string ['r: Region, 's: Region, 'f: Region, 't: Region](
  reg: RegionHandle 'r,
  str: String 's,
  from: String 'f,
  to: String 't
) -> String 'r {
  let flen = from.size ();
  if flen == 0 {
    return reg.copy_string str;
  };
  let slen = str.size ();
  let sb = StringBuilder.mk reg;
  let pos: i64 = 0;
  for pos < slen {
    let found = str.find (from, pos);
    if found < 0 {
      sb.append (str.substr (pos, slen - pos));
      break;
    };
    sb.append (str.substr (pos, found - pos));
    sb.append to;
    pos <- found + flen;
  };
  sb.freeze ()
}

fn trim_ws ['r: Region](s: String 'r) -> String 'r {
  let n = s.size ();
  let start: i64 = 0;
  for start < n {
    let c = s.at start;
    if c == ' ' || c == '\t' || c == '\r' || c == '\n' {
      start <- start + 1;
    } else {
      break;
    };
  };
  let end = n;
  for end > start {
    let c = s.at (end - 1);
    if c == ' ' || c == '\t' || c == '\r' || c == '\n' {
      end <- end - 1;
    } else {
      break;
    };
  };
  s.substr (start, end - start)
}

fn stage_index ['r: Region](stage: String 'r) -> i64 {
  if stage == "parse" {
    1
  } else if stage == "normalize" {
    2
  } else if stage == "infer" {
    3
  } else if stage == "typecheck" {
    4
  } else if stage == "cpp_codegen" {
    5
  } else if stage == "cpp_compile" {
    6
  } else {
    999
  }
}

pub type TestDirectives ['r: Region] = struct {
  skipped_stages: Set 'r (String 'r),
  typecheck_options: TypecheckOptions,
  expect_error_stage: String 'r
}

impl ['r: Region] (TestDirectives 'r) {
  fn parse_from_file ['p: Region](reg: RegionHandle 'r, filepath: String 'p) -> TestDirectives 'r {
    let skipped: Set 'r (String 'r) = Set.mk reg;
    let opts: TypecheckOptions = struct {
      skip_default_context = false,
      skip_term_typechecker = false,
      skip_undefined_term_checks = false
    };
    let expect_err = reg.copy_string "";
    match read_file (reg, filepath) {
      none _ => struct {
        skipped_stages = skipped,
        typecheck_options = opts,
        expect_error_stage = expect_err
      },
      some content => {
        let n = content.size ();
        let pos: i64 = 0;
        for pos < n {
          let nl = content.find ("\n", pos);
          let line_end = if nl < 0 { n } else { nl };
          let raw_line = content.substr (pos, line_end - pos);
          pos <- if nl < 0 { n } else { nl + 1 };

          let line = trim_ws raw_line;
          if line.size () == 0 {
            continue;
          };
          if !(line.starts_with "//") {
            break;
          };
          let at_pos = line.find ("@", 0);
          if at_pos < 0 {
            continue;
          };
          let colon_pos = line.find (":", at_pos);
          if colon_pos < 0 {
            continue;
          };
          let directive = line.substr (at_pos + 1, colon_pos - (at_pos + 1));
          let args = trim_ws (line.substr (colon_pos + 1, line.size () - (colon_pos + 1)));

          if directive == "expect-error" {
            expect_err <- args;
          } else if directive == "skip-stage" {
            let apos: i64 = 0;
            let an = args.size ();
            for apos < an {
              let comma = args.find (",", apos);
              let end_p = if comma < 0 { an } else { comma };
              let st = trim_ws (args.substr (apos, end_p - apos));
              if st.size () > 0 {
                skipped.insert st;
              };
              apos <- if comma < 0 { an } else { comma + 1 };
            };
          } else if directive == "typecheck-option" {
            if args.find ("skip_undefined_term_checks=true", 0) >= 0 {
              opts.skip_undefined_term_checks <- true;
            } else if args.find ("skip_default_context=true", 0) >= 0 {
              opts.skip_default_context <- true;
            };
          };
        };
        struct {
          skipped_stages = skipped,
          typecheck_options = opts,
          expect_error_stage = expect_err
        }
      }
    }
  }

  fn expects_error (self: &(TestDirectives 'r), stage: String 'r) -> bool {
    self.expect_error_stage == stage
  }

  fn should_run_stage (self: &(TestDirectives 'r), stage: String 'r) -> bool {
    if self.skipped_stages.contains (&stage) {
      return false;
    };
    if self.expect_error_stage.size () > 0 {
      if stage_index stage > stage_index self.expect_error_stage {
        return false;
      };
    };
    true
  }
}

pub fn default_typecheck_options () -> TypecheckOptions {
  struct {
    skip_default_context = false,
    skip_term_typechecker = false,
    skip_undefined_term_checks = false
  }
}

pub fn expect_true (cond: bool, msg: String Static, fails: &i32) -> () {
  if !cond {
    let err_out = Stderr.mk ();
    format (&err_out, "FAIL: {msg}\n");
    *fails <- *fails + 1;
  };
}

pub fn expect_eq_str ['r: Region](got: String 'r, want: String Static, label: String Static, fails: &i32) -> () {
  if got != want {
    let err_out = Stderr.mk ();
    format (&err_out, "FAIL ({label}): got \"{got}\", want \"{want}\"\n");
    *fails <- *fails + 1;
  };
}

pub fn diff_out_regen ['r: Region, 'w: Region](
  reg: RegionHandle 'r,
  got: String 'r,
  want_file: String 'w,
  regen: bool
) -> Optional (String 'r) {
  if regen {
    if !(write_file (want_file, got)) {
      let sb = StringBuilder.mk reg;
      format (&sb, "Failed to regenerate golden file: {want_file}");
      return Optional.some (sb.freeze ());
    };
  };
  match read_file (reg, want_file) {
    none _ => {
      let sb = StringBuilder.mk reg;
      format (&sb, "Could not read golden file \"{want_file}\"");
      Optional.some (sb.freeze ())
    },
    some want => {
      if got == want {
        Optional.none ()
      } else {
        let sb = StringBuilder.mk reg;
        format (&sb, "Golden mismatch for \"{want_file}\":\n--- Expected (want)\n{want}\n+++ Actual (got)\n{got}");
        Optional.some (sb.freeze ())
      }
    }
  }
}
