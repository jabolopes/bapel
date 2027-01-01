pub module bapel.args

imports {
  bapel.collections
  bapel.core
  bapel.region
}

impls {
  "args_impl.h"
}

extern {
  pub type Argc
  pub type Argv
  pub init: (Argc, Argv) -> ()
  pub get_args: forall ['r: Region] RegionHandle 'r -> Vec 'r (String 'r)
}
