module /* tests/testdata/in/coherence_violation.bpl:2 */coherence_violation

in "tests/testdata/in/coherence_violation.bpl" in lines 4-6
imports {
  /* tests/testdata/in/coherence_violation.bpl:5 */bapel.core
}

in "tests/testdata/in/coherence_violation.bpl" in lines 8-12 impl ['r] Error for String 'r {
  in "tests/testdata/in/coherence_violation.bpl" in lines 9-11 fn error_code(self: Ptr Self) -> ErrorCode {
  ErrorCode::ok ()
}
}
