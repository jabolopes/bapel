module tests.bench_test

imports {
  bapel.collections
  bapel.core
  bapel.format
  bapel.fs
  bapel.region
  tests.test_util
}

fn parse_i64 ['r: Region](s: String 'r) -> i64 {
  let n = s.size ();
  let val: i64 = 0;
  for i in Range.mk (0, n) {
    let c = s.at i;
    if c >= '0' && c <= '9' {
      val <- val * 10 + i8_to_i64 (c - '0');
    };
  };
  val
}

// Parse a decimal seconds string like "2.08" into milliseconds (2080).
fn parse_sec_to_ms ['r: Region](s: String 'r) -> i64 {
  let n = s.size ();
  let dot = s.find (".", 0);
  if dot < 0 {
    return parse_i64 s * 1000;
  };
  let whole = parse_i64 (s.substr (0, dot));
  let frac_str = s.substr (dot + 1, n - (dot + 1));
  let fn_len = frac_str.size ();
  let frac_ms: i64 = 0;
  if fn_len == 1 {
    frac_ms <- parse_i64 frac_str * 100;
  } else if fn_len == 2 {
    frac_ms <- parse_i64 frac_str * 10;
  } else if fn_len >= 3 {
    frac_ms <- parse_i64 (frac_str.substr (0, 3));
  };
  whole * 1000 + frac_ms
}

fn split_ws ['r: Region, 's: Region](reg: RegionHandle 'r, s: String 's) -> Vec 'r (String 'r) {
  let out: Vec 'r (String 'r) = Vec.mk reg;
  let n = s.size ();
  let i: i64 = 0;
  for i < n {
    for i < n {
      let c = s.at i;
      if c == ' ' || c == '\t' || c == '\r' || c == '\n' {
        i <- i + 1;
      } else {
        break;
      };
    };
    let start = i;
    for i < n {
      let c = s.at i;
      if c == ' ' || c == '\t' || c == '\r' || c == '\n' {
        break;
      };
      i <- i + 1;
    };
    if i > start {
      out.push (reg.copy_string (s.substr (start, i - start)));
    };
  };
  out
}

fn kv_val ['r: Region](tok: String 'r) -> String 'r {
  let eq = tok.find ("=", 0);
  if eq < 0 {
    tok.substr (0, 0)
  } else {
    tok.substr (eq + 1, tok.size () - (eq + 1))
  }
}

fn kv_key ['r: Region](tok: String 'r) -> String 'r {
  let eq = tok.find ("=", 0);
  if eq < 0 {
    tok
  } else {
    tok.substr (0, eq)
  }
}

type RegionBudget = struct {
  max_peak: i64,
  max_total: i64
}

type RegionStat ['r: Region] = struct {
  name: String 'r,
  instances: i64,
  peak: i64,
  total: i64,
  allocs: i64,
  chunk_allocs: i64,
  chunk_frees: i64,
  chunk_bytes: i64
}

type BenchOutput ['r: Region] = struct {
  rc: i64,
  wall_ms: i64,
  user_ms: i64,
  sys_ms: i64,
  max_rss_kb: i64,
  phases: String 'r,
  mem_mgmt: String 'r,
  regions: Vec 'r (RegionStat 'r),
  raw: String 'r
}

fn execute_bench ['r: Region, 'c: Region](reg: RegionHandle 'r, cmd: String 'c) -> BenchOutput 'r {
  let sb = StringBuilder.mk reg;
  format (&sb, "/usr/bin/time -f \"TIME wall=%e user=%U sys=%S max_rss_kb=%M\" {cmd}");
  let res = run_cmd (reg, sb.freeze ());
  let raw = res.1;
  let wall_ms: i64 = 0;
  let user_ms: i64 = 0;
  let sys_ms: i64 = 0;
  let max_rss_kb: i64 = 0;
  let phases_sb = StringBuilder.mk reg;
  let mem_sb = StringBuilder.mk reg;
  let regions: Vec 'r (RegionStat 'r) = Vec.mk reg;

  let n = raw.size ();
  let pos: i64 = 0;
  for pos < n {
    let nl = raw.find ("\n", pos);
    let end_p = if nl < 0 { n } else { nl };
    let line = raw.substr (pos, end_p - pos);
    pos <- if nl < 0 { n } else { nl + 1 };

    if line.starts_with "TIME " {
      let toks = split_ws (reg, line);
      let tn = toks.size ();
      for i in Range.mk (1, tn) {
        let tok = toks.get i;
        let k = kv_key tok;
        let v = kv_val tok;
        if k == "wall" {
          wall_ms <- parse_sec_to_ms v;
        } else if k == "user" {
          user_ms <- parse_sec_to_ms v;
        } else if k == "sys" {
          sys_ms <- parse_sec_to_ms v;
        } else if k == "max_rss_kb" {
          max_rss_kb <- parse_i64 v;
        };
      };
    } else if line.starts_with "PHASE " {
      let toks = split_ws (reg, line);
      if toks.size () >= 3 {
        if phases_sb.size () > 0 {
          phases_sb.append "  |  ";
        };
        let pname = toks.get 1;
        let pms = kv_val (toks.get 2);
        format (&phases_sb, "{pname}={pms}ms");
      };
    } else if line.starts_with "MEM " {
      let toks = split_ws (reg, line);
      let tn = toks.size ();
      for i in Range.mk (1, tn) {
        if i > 1 {
          mem_sb.append "  |  ";
        };
        mem_sb.append (toks.get i);
      };
    } else if line.starts_with "REGION " {
      let toks = split_ws (reg, line);
      let tn = toks.size ();
      if tn >= 2 {
        let rname = toks.get 1;
        let inst: i64 = 0;
        let peak: i64 = 0;
        let total: i64 = 0;
        let allocs: i64 = 0;
        let ca: i64 = 0;
        let cf: i64 = 0;
        let cb: i64 = 0;
        for i in Range.mk (2, tn) {
          let tok = toks.get i;
          let k = kv_key tok;
          let v = parse_i64 (kv_val tok);
          if k == "instances" {
            inst <- v;
          } else if k == "peak" {
            peak <- v;
          } else if k == "total" {
            total <- v;
          } else if k == "allocs" {
            allocs <- v;
          } else if k == "chunk_allocs" {
            ca <- v;
          } else if k == "chunk_frees" {
            cf <- v;
          } else if k == "chunk_bytes" {
            cb <- v;
          };
        };
        regions.push (struct {
          name = rname,
          instances = inst,
          peak = peak,
          total = total,
          allocs = allocs,
          chunk_allocs = ca,
          chunk_frees = cf,
          chunk_bytes = cb
        });
      };
    };
  };

  struct {
    rc = res.0,
    wall_ms = wall_ms,
    user_ms = user_ms,
    sys_ms = sys_ms,
    max_rss_kb = max_rss_kb,
    phases = phases_sb.freeze (),
    mem_mgmt = mem_sb.freeze (),
    regions = regions,
    raw = raw
  }
}

fn fmt_bytes ['r: Region](reg: RegionHandle 'r, n: i64) -> String 'r {
  let sb = StringBuilder.mk reg;
  if n >= 1048576 {
    let mb = n / 1048576;
    let rem = n - mb * 1048576;
    let tenths = rem * 10 / 1048576;
    format (&sb, "{mb}.{tenths} MB");
  } else if n >= 1024 {
    let kb = n / 1024;
    let rem = n - kb * 1024;
    let tenths = rem * 10 / 1024;
    format (&sb, "{kb}.{tenths} KB");
  } else {
    format (&sb, "{n} B");
  };
  sb.freeze ()
}

fn pad_right ['r: Region, 's: Region](reg: RegionHandle 'r, s: String 's, width: i64) -> String 'r {
  let sb = StringBuilder.mk reg;
  sb.append s;
  let n = s.size ();
  let i = n;
  for i < width {
    sb.append " ";
    i <- i + 1;
  };
  sb.freeze ()
}

fn pad_left ['r: Region, 's: Region](reg: RegionHandle 'r, s: String 's, width: i64) -> String 'r {
  let sb = StringBuilder.mk reg;
  let n = s.size ();
  let i = n;
  for i < width {
    sb.append " ";
    i <- i + 1;
  };
  sb.append s;
  sb.freeze ()
}

fn i64_str ['r: Region](reg: RegionHandle 'r, v: i64) -> String 'r {
  let sb = StringBuilder.mk reg;
  format (&sb, "{v}");
  sb.freeze ()
}

pub fn main () -> i32 {
  region reg : Global {
    let out = Stdout.mk ();
    let err_out = Stderr.mk ();

    if !(exists "./bpl") {
      format (&err_out, "ERROR: ./bpl not found. Run `make bpl` first.\n");
      return 1;
    };

    // Load budgets from tests/bench_budgets.txt
    let region_budgets: Map reg (String reg) RegionBudget = Map.mk reg;
    let max_user_ms: i64 = 0;
    let min_loc_per_sec: i64 = 0;
    match read_file (reg, "tests/bench_budgets.txt") {
      none _ => {
        format (&err_out, "ERROR: failed to read tests/bench_budgets.txt\n");
        return 1;
      },
      some content => {
        let n = content.size ();
        let pos: i64 = 0;
        for pos < n {
          let nl = content.find ("\n", pos);
          let end_p = if nl < 0 { n } else { nl };
          let line = content.substr (pos, end_p - pos);
          pos <- if nl < 0 { n } else { nl + 1 };
          let toks = split_ws (reg, line);
          let tn = toks.size ();
          if tn == 0 {
            continue;
          };
          let first = toks.get 0;
          if first.starts_with "#" {
            continue;
          };
          if first == "region" && tn == 4 {
            region_budgets.insert (toks.get 1, struct {
              max_peak = parse_i64 (toks.get 2),
              max_total = parse_i64 (toks.get 3)
            });
          } else if first == "max_user_ms" && tn == 2 {
            max_user_ms <- parse_i64 (toks.get 1);
          } else if first == "min_loc_per_sec" && tn == 2 {
            min_loc_per_sec <- parse_i64 (toks.get 1);
          };
        };
      }
    };

    let ts_loc = count_bpl_loc "bapel/compiler/ts.bpl" + count_bpl_loc "bapel/compiler/ts";
    let all_loc = count_bpl_loc "bapel" + count_bpl_loc "bin";

    // 1. Informational: bpl cc bapel/compiler/ts.bpl
    let r1 = execute_bench (reg, "./bpl cc --stats bapel/compiler/ts.bpl");
    if r1.rc != 0 {
      let raw1 = r1.raw;
      format (&err_out, "ERROR: bpl cc bapel/compiler/ts.bpl failed:\n{raw1}\n");
      return 1;
    };
    let r1_loc_s = if r1.user_ms > 0 { ts_loc * 1000 / r1.user_ms } else { 0 };
    let r1_rss_mb = r1.max_rss_kb / 1024;
    let r1_wall = r1.wall_ms;
    let r1_user = r1.user_ms;
    let r1_phases = r1.phases;
    let r1_mem = r1.mem_mgmt;
    format (&out, "\n=== bpl cc bapel/compiler/ts.bpl ===\n");
    format (&out, "  Wall: {r1_wall}ms | User: {r1_user}ms | Peak RSS: {r1_rss_mb} MB | Throughput: {r1_loc_s} LOC/s ({ts_loc} LOC)\n");
    if r1_phases.size () > 0 {
      format (&out, "  Phases:     {r1_phases}\n");
    };
    if r1_mem.size () > 0 {
      format (&out, "  MemMgmt:    {r1_mem}\n");
    };
    format (&out, "  Region                   Inst       Peak      Total    Allocs   Chunks  ChunkBytes\n");
    for rs in r1.regions {
      let c_name = pad_right (reg, rs.name, 22);
      let c_inst = pad_left (reg, i64_str (reg, rs.instances), 6);
      let c_peak = pad_left (reg, fmt_bytes (reg, rs.peak), 10);
      let c_tot = pad_left (reg, fmt_bytes (reg, rs.total), 10);
      let c_all = pad_left (reg, i64_str (reg, rs.allocs), 9);
      let ch_sb = StringBuilder.mk reg;
      let ca = rs.chunk_allocs;
      let cf = rs.chunk_frees;
      format (&ch_sb, "{ca}/{cf}");
      let c_ch = pad_left (reg, ch_sb.freeze (), 8);
      let c_cb = pad_left (reg, fmt_bytes (reg, rs.chunk_bytes), 11);
      format (&out, "  {c_name} {c_inst} {c_peak} {c_tot} {c_all} {c_ch} {c_cb}\n");
    };

    // 2. Budget-enforced: bpl build --codegen-only --stats bin.main (retry once on transient timing failure)
    let r2 = execute_bench (reg, "./bpl build --codegen-only --stats bin.main");
    if r2.rc != 0 {
      let raw2 = r2.raw;
      format (&err_out, "ERROR: bpl build --codegen-only bin.main failed:\n{raw2}\n");
      return 1;
    };
    let loc_per_sec = if r2.user_ms > 0 { all_loc * 1000 / r2.user_ms } else { 0 };
    if (max_user_ms > 0 && r2.user_ms > max_user_ms) || (min_loc_per_sec > 0 && loc_per_sec < min_loc_per_sec) {
      r2 <- execute_bench (reg, "./bpl build --codegen-only --stats bin.main");
      if r2.rc != 0 {
        let raw2b = r2.raw;
        format (&err_out, "ERROR: bpl build --codegen-only bin.main failed on retry:\n{raw2b}\n");
        return 1;
      };
      loc_per_sec <- if r2.user_ms > 0 { all_loc * 1000 / r2.user_ms } else { 0 };
    };

    let r2_rss_mb = r2.max_rss_kb / 1024;
    let r2_wall = r2.wall_ms;
    let r2_user = r2.user_ms;
    let r2_phases = r2.phases;
    let r2_mem = r2.mem_mgmt;
    format (&out, "\n=== bpl build --codegen-only bin.main ===\n");
    format (&out, "  Wall: {r2_wall}ms | User: {r2_user}ms | Peak RSS: {r2_rss_mb} MB | Throughput: {loc_per_sec} LOC/s ({all_loc} LOC)\n");
    if r2_phases.size () > 0 {
      format (&out, "  Phases:     {r2_phases}\n");
    };
    if r2_mem.size () > 0 {
      format (&out, "  MemMgmt:    {r2_mem}\n");
    };

    let fails: i32 = 0;
    if max_user_ms > 0 {
      let st = if r2.user_ms <= max_user_ms { "OK" } else { "FAIL" };
      format (&out, "  Timing budget:     user={r2_user} ms <= {max_user_ms} ms  [{st}]\n");
      if r2.user_ms > max_user_ms {
        fails <- fails + 1;
      };
    };
    if min_loc_per_sec > 0 {
      let st = if loc_per_sec >= min_loc_per_sec { "OK" } else { "FAIL" };
      format (&out, "  Throughput budget: {loc_per_sec} LOC/s >= {min_loc_per_sec} LOC/s  [{st}]\n");
      if loc_per_sec < min_loc_per_sec {
        fails <- fails + 1;
      };
    };
    if r2.regions.size () == 0 {
      format (&err_out, "FAIL: no REGION stats found in stderr\n");
      return 1;
    };

    format (&out, "  Region                  Inst       Peak      Limit      Total      Limit    Chunks  Status\n");
    for rs in r2.regions {
      let rname = rs.name;
      let peak = rs.peak;
      let total = rs.total;
      let ca = rs.chunk_allocs;
      let cf = rs.chunk_frees;
      let ch_sb = StringBuilder.mk reg;
      format (&ch_sb, "{ca}/{cf}");
      let c_name = pad_right (reg, rname, 22);
      let c_inst = pad_left (reg, i64_str (reg, rs.instances), 5);
      let c_peak = pad_left (reg, fmt_bytes (reg, peak), 10);
      let c_tot = pad_left (reg, fmt_bytes (reg, total), 10);
      let c_ch = pad_left (reg, ch_sb.freeze (), 9);

      if ca != cf {
        format (&err_out, "FAIL: {rname} leaked chunks ({ca} != {cf})\n");
        fails <- fails + 1;
      };
      match region_budgets.get (&rname) {
        none _ => {
          let c_na = pad_left (reg, "N/A", 10);
          format (&out, "  {c_name} {c_inst} {c_peak} {c_na} {c_tot} {c_na} {c_ch}    FAIL\n");
          format (&err_out, "FAIL: {rname} has no budget in tests/bench_budgets.txt\n");
          fails <- fails + 1;
        },
        some b => {
          let max_p = b.max_peak;
          let max_t = b.max_total;
          let ok = peak <= max_p && total <= max_t && ca == cf;
          let c_lp = pad_left (reg, fmt_bytes (reg, max_p), 10);
          let c_lt = pad_left (reg, fmt_bytes (reg, max_t), 10);
          let st = if ok { "     OK" } else { "   FAIL" };
          format (&out, "  {c_name} {c_inst} {c_peak} {c_lp} {c_tot} {c_lt} {c_ch} {st}\n");
          if !ok {
            fails <- fails + 1;
          };
        }
      };
    };

    if fails != 0 {
      1
    } else {
      format (&out, "All performance budgets PASSED.\n");
      0
    }
  }
}
