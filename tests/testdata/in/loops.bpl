// @skip-stage: cpp_compile
module loops

imports {
  bapel.core
  bapel.format
}

fn testLoop() -> () {
  let i: i64 = 0;
  for i < 10 {
    print [i8] 1;
    i <- i + 1
  };
  ()
}

fn testBreakContinueReturn(n: i64) -> i64 {
  let i: i64 = 0;
  let sum: i64 = 0;
  for i < n {
    i <- i + 1;
    if i == 2 { continue; }
    if i == 5 { break; }
    if i == 9 { return 99; }
    sum <- sum + i;
  }
  sum
}

fn testTailForLoop(n: i64) -> () {
  let i: i64 = 0;
  for i < n {
    i <- i + 1;
    if i == 2 { continue; }
    if i == 5 { break; }
    if i == 9 { return (); }
    print [i8] 1;
  }
}

fn testTailForEndingWithReturn(n: i64) -> () {
  for n > 0 {
    return ();
  }
}

fn testTailForEndingWithBreak(n: i64) -> () {
  for n > 0 {
    break;
  }
}

fn testTailForEndingWithContinue(n: i64) -> () {
  for n > 0 {
    continue;
  }
}

fn testInfiniteLoop(n: i64) -> i64 {
  let i: i64 = 0;
  for {
    if i >= n { break; }
    i <- i + 1;
  }
  i
}

fn checkStep(i: i64) -> Result bool i64 {
  if i < 5 { Result.ok true } else { Result.ok false }
}

fn testTryInForCondition() -> Result i64 i64 {
  let i: i64 = 0;
  for checkStep i? {
    i <- i + 1;
  }
  Result.ok i
}

fn testBreakInMatch(opt: Optional i64) -> i64 {
  let sum: i64 = 0;
  for {
    match opt {
      some v => {
        sum <- sum + v;
        break;
      },
      none _ => { break; }
    }
  }
  sum
}
