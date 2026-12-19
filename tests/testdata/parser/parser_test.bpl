module /* tests/testdata/in/parser_test.bpl:2 */parser

in "tests/testdata/in/parser_test.bpl" in lines 4-7
imports {
  /* tests/testdata/in/parser_test.bpl:5 */core
  /* tests/testdata/in/parser_test.bpl:6 */vec
}

in "tests/testdata/in/parser_test.bpl" in lines 9-12
impls {
  /* tests/testdata/in/parser_test.bpl:10 */ "f1.bpl"
  /* tests/testdata/in/parser_test.bpl:11 */ "f2.cc"
}

/* tests/testdata/in/parser_test.bpl:14 */ pub f: i8

in "tests/testdata/in/parser_test.bpl" in lines 16-27 fn assign() -> () {
  r <- 1
  r <- x
  (r1, r2) <- (a1, a2)
  r <- f0 ()
  r <- f1 x
  r <- f2 (x, y)
  r <- x.1
  r <- x.y
  r <- - (0, a)
  r <- + (a, b)
}

in "tests/testdata/in/parser_test.bpl" in lines 29-40 fn expression() -> () {
  x
  f0 ()
  f1 x
  f2 (x, y)
  a.1
  a.x
  - (0, a)
  + (a, b)
  ! a
  1 [i8]
}

in "tests/testdata/in/parser_test.bpl" in lines 42-54 fn operators() -> () {
  != (a, b)
  == (a, b)
  > (a, b)
  >= (a, b)
  < (a, b)
  <= (a, b)
  + (a, b)
  - (a, b)
  * (a, b)
  / (a, b)
  ! a
}

in "tests/testdata/in/parser_test.bpl" in lines 56-59 fn projection() -> () {
  x.a
  x.a ()
}

in "tests/testdata/in/parser_test.bpl" in lines 61-87 fn term() -> () {
  x <- 1
  ifelse (x, {
  0
}, {
  1
})
  ifelse (! x, {
  0
}, {
  1
})
  ifelse (x [i8], {
  0
}, {
  1
})
  ()
  (x, x)
  x
}

in "tests/testdata/in/parser_test.bpl" in lines 89-91 fn fn1() -> () {
  ()
}

in "tests/testdata/in/parser_test.bpl" in lines 93-95 fn fn2(a: i32) -> () {
  ()
}

in "tests/testdata/in/parser_test.bpl" in lines 97-99 fn fn3() -> i64 {
  ()
}

in "tests/testdata/in/parser_test.bpl" in lines 101-103 fn fn4(a: [i32, 9223372036854775807], b: i64) -> () {
  ()
}

in "tests/testdata/in/parser_test.bpl" in lines 105-107 fn fn5(a: [i32, 9223372036854775807], b: i64) -> (i32, [i64, 9223372036854775807]) {
  ()
}

in "tests/testdata/in/parser_test.bpl" in lines 109-111 fn fn6 ['a](x: 'a) -> 'a {
  ()
}

in "tests/testdata/in/parser_test.bpl" in lines 113-115 fn fn7 ['a, 'b](x: 'a, y: 'b) -> ('a, 'b) {
  ()
}

in "tests/testdata/in/parser_test.bpl" in lines 117-182 fn matchTerms() -> () {
  case v { none l -> l }
  case v {
    none l -> l
    some r -> v1
}
  case v { none l -> l }
  case v {
    none l -> l
    some r -> v1
}
  case v {
    none l -> {
  l
}
    some r -> v1
}
  case v {
    none l -> {
  l
}
    some r -> v1
}
  case v {
    none l -> {
  l
}
    some r -> {
  v1
}
}
  let v2: V = case v { none l -> l }
  let v2: V = case v {
    none l -> l
    some r -> v1
}
  let v2: V = case v { none l -> l }
  let v2: V = case v {
    none l -> l
    some r -> v1
}
  let v2: V = case v {
    none l -> {
  l
}
    some r -> v1
}
  let v2: V = case v {
    none l -> {
  l
}
    some r -> v1
}
  let v2: V = case v {
    none l -> {
  l
}
    some r -> {
  v1
}
}
  let v2: V = case variant{V left = l} {
    left l -> {
  l
}
    right r -> 0
}
  ()
}

in "tests/testdata/in/parser_test.bpl" in lines 184-219 fn structTerms() -> () {
  struct{}
  struct{a = 0}
  struct{a = 0, b = 1}
  struct{a = 0}
  struct{a = 0, b = 1}
  let s: S = struct{}
  let s: S = struct{a = 0}
  let s: S = struct{a = 0, b = 1}
  let s: S = struct{a = 0}
  let s: S = struct{a = 0, b = 1}
  s <- struct{}
  s <- struct{a = 0}
  s <- struct{a = 0, b = 1}
  s <- struct{a = 0}
  s <- struct{a = 0, b = 1}
  ()
}

in "tests/testdata/in/parser_test.bpl" in lines 221-238 fn variantTerms() -> () {
  variant{V left = l}
  variant{V left = l}
  let v: V = variant{V left = l}
  let v: V = variant{V left = l}
  v <- variant{V left = l}
  v <- variant{P left = l}
  ()
}

in "tests/testdata/in/parser_test.bpl" in lines 241-244 fn comments() -> () {
  ()
}

in "tests/testdata/in/parser_test.bpl" in lines 246-252 fn conditionals() -> () {
  ifelse (a, {
  b
}, {
  ()
})
  ifelse (a, {
  b
}, {
  c
})
  ifelse (a, {
  b
}, ifelse (c, {
  d
}, {
  ()
}))
  ifelse (a, {
  b
}, ifelse (c, {
  d
}, {
  e
}))
  ()
}

in "tests/testdata/in/parser_test.bpl" in lines 254-261 fn blocks() -> () {
  {
  ()
}
  {
  {
  ()
}
  {
  ()
}
}
  ()
}

in "tests/testdata/in/parser_test.bpl" in lines 263-268 fn loops() -> () {
  for < (x, 10) {
  ()
}
  ()
}

/* tests/testdata/in/parser_test.bpl:270 */ x: i8

/* tests/testdata/in/parser_test.bpl:271 */ x: i16

/* tests/testdata/in/parser_test.bpl:272 */ x: struct{}

/* tests/testdata/in/parser_test.bpl:273 */ x: struct{a: i8}

/* tests/testdata/in/parser_test.bpl:274 */ x: struct{a: i8, b: i16}

/* tests/testdata/in/parser_test.bpl:275-277 */ x: struct{a: i8}

/* tests/testdata/in/parser_test.bpl:278-281 */ x: struct{a: i8, b: i16}

/* tests/testdata/in/parser_test.bpl:282 */ x: variant{left i8}

/* tests/testdata/in/parser_test.bpl:283 */ x: variant{left i8, right i16}

/* tests/testdata/in/parser_test.bpl:284-286 */ x: variant{left i8}

/* tests/testdata/in/parser_test.bpl:287-290 */ x: variant{left i8, right i16}

/* tests/testdata/in/parser_test.bpl:291 */ x: ()

/* tests/testdata/in/parser_test.bpl:292 */ x: (i8, i16)

/* tests/testdata/in/parser_test.bpl:293 */ x: [i8, 10]

/* tests/testdata/in/parser_test.bpl:294 */ x: () -> ()

/* tests/testdata/in/parser_test.bpl:295 */ x: i8 -> i16

/* tests/testdata/in/parser_test.bpl:296 */ x: i8 -> (i8, i16)

/* tests/testdata/in/parser_test.bpl:297 */ x: (i8, i16) -> i8

/* tests/testdata/in/parser_test.bpl:298 */ x: (i8, i16) -> (i8, i16)

/* tests/testdata/in/parser_test.bpl:299 */ x: forall ['a] 'a -> 'a

/* tests/testdata/in/parser_test.bpl:301 */ type T = struct{}

/* tests/testdata/in/parser_test.bpl:302 */ type T = struct{a: i8}

/* tests/testdata/in/parser_test.bpl:303 */ type T = struct{a: i8, b: i16}

/* tests/testdata/in/parser_test.bpl:304-306 */ type T = struct{a: i8}

/* tests/testdata/in/parser_test.bpl:307-310 */ type T = struct{a: i8, b: i16}

/* tests/testdata/in/parser_test.bpl:311 */ type T = variant{left i8}

/* tests/testdata/in/parser_test.bpl:312 */ type T = variant{left i8, right i16}

/* tests/testdata/in/parser_test.bpl:313-315 */ type T = variant{left i8}

/* tests/testdata/in/parser_test.bpl:316-319 */ type T = variant{left i8, right i16}
