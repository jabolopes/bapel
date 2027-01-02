module /* tests/testdata/in/bad_recursive_type_non_regular.bpl:2 */bad_recursive_type_non_regular

/* tests/testdata/in/bad_recursive_type_non_regular.bpl:5-8 */ type Nested :: ∗ -> ∗ = fun (a) (variant{nil (), cons ('a, Ptr (Nested ('a, 'a)))})
