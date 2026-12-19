module /* tests/testdata/in/bad_recursive_type_non_contractive.bpl:2 */bad_recursive_type_non_contractive

/* tests/testdata/in/bad_recursive_type_non_contractive.bpl:4 */ type Loop = Loop

in "tests/testdata/in/bad_recursive_type_non_contractive.bpl" in lines 6-8 fn f(x: Loop) -> Loop {
  x
}
