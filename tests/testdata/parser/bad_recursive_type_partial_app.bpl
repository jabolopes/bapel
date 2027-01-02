module /* tests/testdata/in/bad_recursive_type_partial_app.bpl:2 */bad_recursive_type_partial_app

/* tests/testdata/in/bad_recursive_type_partial_app.bpl:5-9 */ type Partial :: ∗ -> ∗ -> ∗ = fun (a) (fun (b) (struct{x: 'a, y: 'b, next: Ptr (Partial 'a)}))
