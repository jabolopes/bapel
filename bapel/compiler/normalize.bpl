module bapel.compiler.normalize

imports {
  bapel.compiler.ast
  bapel.compiler.ir
  bapel.compiler.parser
}

impls {
  "normalize/rewrite_recursive_types.bpl"
  "normalize/decl_utils.bpl"
  "normalize/desugar.bpl"
  "normalize/resolve_names.bpl"
  "normalize/normalizer.bpl"
}
