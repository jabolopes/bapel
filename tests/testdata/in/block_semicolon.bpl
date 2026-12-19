module block_semicolon

imports {
  bapel.collections
  bapel.core
  bapel.region
}

// 1. Function returning () whose body ends with a non-unit expression + ';'
pub fn push_one ['r: Region](v: &Vec 'r i64, x: i64) -> () {
  v.push x;
}

// 2. Block ending with let statement + ';' evaluates to ()
pub fn let_only() -> () {
  let x = 42;
}

// 3. Control-flow blocks (if, match, for-in) ending in ';' evaluate to (),
//    while diverging statements (return, break, continue) still unify with any type.
pub fn test_blocks(flag: bool) -> i64 {
  region r : Global {
    let v = Vec::mk [r, i64] r;

    // if without else ending in ';'
    if flag {
      v.push 10;
    }

    // match arm ending in ';' vs '()'
    let opt = Optional::some 20;
    match opt {
      some x => {
        v.push x;
      },
      none _ => ()
    }

    // for-in body ending in ';'
    let copy = Vec::mk [r, i64] r;
    for x in v {
      copy.push x;
    }

    // Diverging return inside if/else with non-unit return type
    let early = if !flag {
      return 0;
    } else {
      1
    };

    // Diverging break/continue inside for-in
    let sum = 0;
    for x in copy {
      if x == 10 {
        continue;
      }
      sum <- sum + x;
      if sum > 100 {
        break;
      }
    }

    // Trailing expression without ';' returns its value
    sum + early
  }
}
