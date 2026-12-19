module /* tests/testdata/in/conditionals.bpl:1 */conditionals

in "tests/testdata/in/conditionals.bpl" in lines 3-61 fn conditionals() -> () {
  true
  false
  ifelse (true, {
  true
  ()
}, {
  ()
})
  ifelse (! true, {
  false
  ()
}, {
  ()
})
  ifelse (== (true, false), {
  false
  ()
}, {
  ()
})
  let v1: bool = ifelse (== (true, false), {
  false
}, {
  true
})
  ifelse (== (true, false), {
  false
}, ifelse (== (false, true), {
  true
}, {
  false
}))
  let v2: bool = ifelse (== (true, false), {
  false
}, ifelse (== (false, true), {
  true
}, {
  false
}))
  ifelse (== (true, false), {
  false
}, ifelse (== (false, true), {
  true
}, {
  false
}))
  let v3: bool = ifelse (== (true, false), {
  false
}, ifelse (== (false, true), {
  true
}, {
  false
}))
  ()
}

in "tests/testdata/in/conditionals.bpl" in lines 63-69 fn ifLastTerm() -> bool {
  ifelse (true, {
  false
}, {
  true
})
}

in "tests/testdata/in/conditionals.bpl" in lines 71-73 fn ftrue() -> bool {
  true
}

in "tests/testdata/in/conditionals.bpl" in lines 75-77 fn id ['a](x: 'a) -> 'a {
  x
}

in "tests/testdata/in/conditionals.bpl" in lines 79-81 fn fconst ['a, 'b](x: 'a, y: 'b) -> 'a {
  x
}

in "tests/testdata/in/conditionals.bpl" in lines 83-113 fn conditionalsPolymorphic() -> bool {
  ifelse (id [bool] true, {
  id [bool] true
}, {
  id [bool] false
})
  ifelse (id true, {
  id true
}, {
  id false
})
  ifelse (fconst [bool, ()] (true, ()), {
  true
}, {
  false
})
  ifelse (fconst (true, ()), {
  true
}, {
  false
})
  ifelse (== (id true, id false), {
  == (id true, id false)
}, {
  == (id false, id true)
})
}
