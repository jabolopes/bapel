module /* tests/testdata/in/order.bpl:3 */order

in "tests/testdata/in/order.bpl" in lines 5-7 fn mkC() -> C {
  struct{b = struct{a = mkA ()}}
}

/* tests/testdata/in/order.bpl:9 */ type C = struct{b: B}

/* tests/testdata/in/order.bpl:11 */ type B = struct{a: A}

/* tests/testdata/in/order.bpl:13 */ mkA: () -> A

/* tests/testdata/in/order.bpl:15 */ type A

/* tests/testdata/in/order.bpl:17 */ type a

/* tests/testdata/in/order.bpl:19 */ type b = struct{a: a}

/* tests/testdata/in/order.bpl:21 */ type c = struct{b: b}

/* tests/testdata/in/order.bpl:23 */ mka: () -> a
