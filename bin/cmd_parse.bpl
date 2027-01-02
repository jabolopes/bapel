implements bin.main

imports {
  bapel.collections
  bapel.compiler.parser
  bapel.core
  bapel.format
  bapel.region
}

scope ['r: Region] {
  fn cmd_parse(reg: RegionHandle 'r, args: &Vec 'r (String 'r)) -> i32 {
    let subArgs = getSubArgs (reg, args, 2);
    let (parse_code, parse_out) = bapel_parser::run (reg, &subArgs);
    print parse_out;
    cast [i32, i64] parse_code
  }
}
