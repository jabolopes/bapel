module tests.thread_test

imports {
  bapel.collections
  bapel.core
  bapel.format
  bapel.region
  bapel.sync
  bapel.thread
  tests.test_util
}

fn test_mutex(fails: &i32) -> () {
  let pool = ThreadPool.mk 4;
  region reg : Global {
    let counter = mutex_mk [reg, i64] (reg, 0);

    pool.parallel_for (100, fn [counter] (i: i64) {
      counter.lock (fn (c: &i64) {
        *c <- *c + 1;
      });
    });

    let total = counter.lock (fn (c: &i64) { *c });
    expect_true (total == 100, "Mutex parallel_for counter", fails);
  };
}

fn test_parallel_map(fails: &i32) -> () {
  let pool = ThreadPool.mk 4;
  region reg : Global {
    let items: Vec reg i64 = Vec.mk reg;
    for i in Range.mk (0, 64) {
      items.push i;
    }

    let results = pool.parallel_map (
      reg,
      &items,
      fn (out_reg: RegionHandle reg, x: &i64) {
        let sb = StringBuilder.mk out_reg;
        format (&sb, "item-{*x}");
        sb.freeze ()
      }
    );

    expect_true (results.size () == 64, "parallel_map size", fails);
    expect_eq_str (results.get 0, "item-0", "parallel_map elem 0", fails);
    expect_eq_str (results.get 63, "item-63", "parallel_map elem 63", fails);
  };
}

fn test_scope(fails: &i32) -> () {
  let pool = ThreadPool.mk 4;
  region reg : Global {
    let sum = mutex_mk [reg, i64] (reg, 0);

    pool.run_scope (fn [sum] (s: &Scope) {
      for i in Range.mk (1, 11) {
        s.spawn (fn [sum, i] (_: ()) {
          sum.lock (fn [i] (v: &i64) {
            *v <- *v + i;
          });
        });
      }
    });

    let total = sum.lock (fn (v: &i64) { *v });
    expect_true (total == 55, "Scope spawn sum 1..10", fails);
  };
}

pub fn main() -> i32 {
  let fails: i32 = 0;
  test_mutex &fails;
  test_parallel_map &fails;
  test_scope &fails;
  if fails > 0 {
    eprint "FAILED\n";
    return 1;
  }
  0
}
