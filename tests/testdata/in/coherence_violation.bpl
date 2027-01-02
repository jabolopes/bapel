// @expect-error: infer
module coherence_violation

imports {
  bapel.core
  bapel.error
}

impl ['r: Region] Error for (String 'r) {
  fn error_code(self: &Self) -> ErrorCode {
    ErrorCode.ok ()
  }
}
