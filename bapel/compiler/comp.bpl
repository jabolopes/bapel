module bapel.compiler.comp

imports {
  bapel.compiler.ir
  bapel.compiler.parser
  bapel.compiler.ts
}

impls {
  "comp/rewrite_recursive_types.bpl"
  "comp/decl_utils.bpl"
  "comp/desugar.bpl"
  "comp/module_finder.bpl"
  "comp/querier.bpl"
  "comp/resolve_names.bpl"
  "comp/normalizer.bpl"
  "comp/typecheck_module.bpl"
}
