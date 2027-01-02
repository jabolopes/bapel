module /* tests/testdata/in/coherence_violation.bpl:2 */coherence_violation

in "tests/testdata/in/coherence_violation.bpl" in lines 4-7
imports {
  /* tests/testdata/in/coherence_violation.bpl:5 */bapel.core
  /* tests/testdata/in/coherence_violation.bpl:6 */bapel.error
}

in "tests/testdata/in/coherence_violation.bpl" in lines 9-13 impl ['r] Error for String 'r {
  in "tests/testdata/in/coherence_violation.bpl" in lines 10-12 fn error_code(self: Ptr Self) -> ErrorCode {
  ErrorCode.ok ()
}
}
