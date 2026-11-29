module bapel.compiler.comp

imports {
  bapel.compiler.ir
  bapel.compiler.ts
}

impls {
  "comp/rewrite_recursive_types.bpl"
  "comp/decl_utils.bpl"
  "comp/typecheck_module.bpl"
}
