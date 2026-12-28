implements bin.main

imports {
  bapel.collections
  bapel.compiler.parser
  bapel.core
  bapel.region
}

scope ['r: Region] {
  fn cmd_parse(reg: RegionHandle 'r, args: &Vec 'r (String 'r)) -> i32 {
    let subArgs = getSubArgs (reg, args, 2);
    let (parse_code, parse_out) = bapel_parser::run (reg, &subArgs);
    print parse_out;
    i64_to_i32 parse_code
  }
}
