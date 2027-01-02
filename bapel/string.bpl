pub module bapel.string

imports {
  bapel.core
}

impls {
  "string_impl.h"
}

extern {
  decl parse_i64_raw: String -> (bool, i64)
}

pub fn parse_i64(s: String) -> Optional i64 {
  let r = parse_i64_raw s;
  if r.0 { Optional.some r.1 } else { Optional.none () }
}
