module /* tests/testdata/in/bad_recursive_type_mutual.bpl:2 */bad_recursive_type_mutual

/* tests/testdata/in/bad_recursive_type_mutual.bpl:4-6 */ type A = struct{b: B}

/* tests/testdata/in/bad_recursive_type_mutual.bpl:8-10 */ type B = struct{a: A}
