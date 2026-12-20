module bapel.compiler.comp

imports {
  bapel.compiler.ir
  bapel.compiler.normalize
  bapel.compiler.parser
  bapel.compiler.ts
}

impls {
  "comp/module_finder.bpl"
  "comp/querier.bpl"
  "comp/typecheck_module.bpl"
}
