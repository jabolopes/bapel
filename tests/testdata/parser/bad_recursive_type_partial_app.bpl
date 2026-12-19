module /* tests/testdata/in/bad_recursive_type_partial_app.bpl:2 */bad_recursive_type_partial_app

in "tests/testdata/in/bad_recursive_type_partial_app.bpl" in lines 4-6
imports {
  /* tests/testdata/in/bad_recursive_type_partial_app.bpl:5 */bapel.core
}

/* tests/testdata/in/bad_recursive_type_partial_app.bpl:8-12 */ type Partial :: ∗ -> ∗ -> ∗ = fun (a) (fun (b) (struct{x: 'a, y: 'b, next: Ptr (Partial 'a)}))
