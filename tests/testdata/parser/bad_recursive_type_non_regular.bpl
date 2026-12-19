module /* tests/testdata/in/bad_recursive_type_non_regular.bpl:2 */bad_recursive_type_non_regular

in "tests/testdata/in/bad_recursive_type_non_regular.bpl" in lines 4-6
imports {
  /* tests/testdata/in/bad_recursive_type_non_regular.bpl:5 */bapel.core
}

/* tests/testdata/in/bad_recursive_type_non_regular.bpl:8-11 */ type Nested :: ∗ -> ∗ = fun (a) (variant{nil (), cons ('a, Ptr (Nested ('a, 'a)))})
