implements bin.main

imports {
  bapel.args
  bapel.core
  bapel.os
  bapel.stl
}

type PackageMapping = struct {
  is_prefix: bool,
  name: stl::string,
  path: stl::string
}

type ModuleFinder = struct {
  modules_by_name: stl::unordered_map stl::string stl::string,
  modules_by_prefix: stl::unordered_map stl::string stl::string
}

type SourceFileQuery = struct {
  import_modules: stl::vector stl::string,
  impl_files: stl::vector stl::string,
  flag_files: stl::vector stl::string,
  declarations: stl::vector stl::string,
  trait_implementations: stl::vector stl::string,
  functions: stl::vector stl::string
}

type ModuleQuery = struct {
  import_modules: stl::vector stl::string,
  impl_files: stl::vector stl::string,
  flag_files: stl::vector stl::string,
  declarations: stl::vector stl::string,
  trait_implementations: stl::vector stl::string,
  functions: stl::vector stl::string
}

fn process_workspace_line(
    line: &stl::string,
    modules_by_prefix: &stl::unordered_map stl::string stl::string,
    modules_by_name: &stl::unordered_map stl::string stl::string) -> () {
  if line.size == 0 {
     return ()
  }
  let line_iss: IStringStream = IStringStream::mk (*line);
  let type_str: stl::string = "".to_string;
  let name: stl::string = "".to_string;
  let path: stl::string = "".to_string;
  if !line_iss.read &type_str {
     return ()
  }
  if !line_iss.read &name {
     return ()
  }
  if !line_iss.read &path {
     return ()
  }
  if type_str == "PREFIX".to_string {
     stl::unordered_map::insert [stl::string, stl::string] (modules_by_prefix, name, path);
     ()
  } else if type_str == "MODULE".to_string {
     stl::unordered_map::insert [stl::string, stl::string] (modules_by_name, name, path);
     ()
  } else {
     ()
  }
}

fn mk_module_finder() -> ModuleFinder {
  let modules_by_name: stl::unordered_map stl::string stl::string = stl::unordered_map::mk [stl::string, stl::string] ();
  let modules_by_prefix: stl::unordered_map stl::string stl::string = stl::unordered_map::mk [stl::string, stl::string] ();
  let ws_file: stl::string = "workspace.bpl".to_string;
  if fs::exists ws_file {
     let args: stl::vector stl::string = stl::vector::mk [stl::string] ();
     stl::vector::push_back [stl::string] (&args, "-workspace".to_string);
     stl::vector::push_back [stl::string] (&args, "-format=flat".to_string);
     stl::vector::push_back [stl::string] (&args, ws_file);
     let res: (i64, stl::string) = bapel_parser::run args;
     if res.0 == 0 {
        let flat_text: stl::string = res.1;
        let iss: IStringStream = IStringStream::mk flat_text;
        let line: stl::string = "".to_string;
        for getline (&iss, &line) {
           process_workspace_line (&line, &modules_by_prefix, &modules_by_name);
        };
     }
  }
  struct {
     modules_by_name = modules_by_name,
     modules_by_prefix = modules_by_prefix
  }
}

fn lookup_by_prefix_step(finder: &ModuleFinder, name: &stl::string) -> (bool, stl::string) {
  let target: stl::string = ".".to_string;
  let index: i64 = name.rfind &target;
  if index == -1 {
     return (false, "".to_string)
  }
  let sv: StringView = stl::string::view name;
  let prefix_sv: StringView = sv.substr (0, index);
  let prefix_str: stl::string = prefix_sv.to_string;
  if stl::unordered_map::contains [stl::string, stl::string] (&(*finder).modules_by_prefix, &prefix_str) {
     let opt_val: Optional stl::string = stl::unordered_map::get [stl::string, stl::string] (&(*finder).modules_by_prefix, &prefix_str);
     return (true, Optional::get_value [stl::string] &opt_val)
  }
  lookup_by_prefix_step (finder, &prefix_str)
}

fn lookup_module(finder: &ModuleFinder, mod_id: &stl::string) -> (bool, stl::string) {
  if stl::unordered_map::contains [stl::string, stl::string] (&(*finder).modules_by_name, mod_id) {
    let opt_val: Optional stl::string = stl::unordered_map::get [stl::string, stl::string] (&(*finder).modules_by_name, mod_id);
    return (true, Optional::get_value [stl::string] &opt_val)
  }
  lookup_by_prefix_step (finder, mod_id)
}

fn base_filename(finder: &ModuleFinder, mod_id: &stl::string) -> stl::string {
  let package_name: stl::string = "".to_string;
  let res: (bool, stl::string) = lookup_module (finder, mod_id);
  if res.0 {
    package_name <- res.1
  };
  let dot: stl::string = ".".to_string;
  let slash: stl::string = "/".to_string;
  let rel_path: stl::string = replaceSeparator (*mod_id, &dot, &slash);
  let full_path: stl::string = fs::join (package_name, rel_path);
  full_path.concat &".bpl".to_string
}

fn impl_filename(base_file: &stl::string, rel_impl: &stl::string) -> stl::string {
  let parent: stl::string = fs::parent_path (*base_file);
  fs::join (parent, *rel_impl)
}

fn query_annotation_file(path: &stl::string) -> SourceFileQuery {
  let import_modules: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let impl_files: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let flag_files: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let declarations: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let trait_implementations: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let functions: stl::vector stl::string = stl::vector::mk [stl::string] ();

  let f: Ifstream = Ifstream::open path;
  if f.is_open {
    let line: stl::string = "".to_string;
    for getline (&f, &line) {
      if line.size > 0 {
        let import_pref: stl::string = "import ".to_string;
        let import_part: stl::string = "import :".to_string;
        let semi: stl::string = ";".to_string;
        if stl::string::starts_with (&line, &import_pref) {
          if !stl::string::starts_with (&line, &import_part) {
            if stl::string::ends_with (&line, &semi) {
              let sv: StringView = stl::string::view &line;
              StringView::remove_prefix (&sv, import_pref.size);
              StringView::remove_suffix (&sv, semi.size);
              stl::vector::push_back [stl::string] (&import_modules, StringView::to_string sv);
              ()
            }
          }
        };
        let bpl_pref: stl::string = "// @bpl: ".to_string;
        if stl::string::starts_with (&line, &bpl_pref) {
          let sv: StringView = stl::string::view &line;
          StringView::remove_prefix (&sv, bpl_pref.size);
          let raw_decl: stl::string = StringView::to_string sv;
          let target: stl::string = " ['a]".to_string;
          let replacement: stl::string = " :: ∗ -> ∗".to_string;
          let pub_type_pref: stl::string = "pub type ".to_string;
          let export_type_pref: stl::string = "export type ".to_string;
          let type_pref: stl::string = "type ".to_string;
          let norm_decl: stl::string = "".to_string;
          if stl::string::starts_with (&raw_decl, &pub_type_pref) {
            norm_decl <- replaceSeparator (raw_decl, &target, &replacement)
          } else if stl::string::starts_with (&raw_decl, &export_type_pref) {
            norm_decl <- replaceSeparator (raw_decl, &target, &replacement)
          } else if stl::string::starts_with (&raw_decl, &type_pref) {
            norm_decl <- replaceSeparator (raw_decl, &target, &replacement)
          } else {
            norm_decl <- raw_decl
          };
          let pub_pref: stl::string = "pub ".to_string;
          let export_pref: stl::string = "export ".to_string;
          if stl::string::starts_with (&norm_decl, &pub_pref) {
            let decl_sv: StringView = stl::string::view &norm_decl;
            StringView::remove_prefix (&decl_sv, pub_pref.size);
            let rest: stl::string = StringView::to_string decl_sv;
            stl::vector::push_back [stl::string] (&declarations, export_pref.concat &rest);
            ()
          } else {
            stl::vector::push_back [stl::string] (&declarations, norm_decl);
            ()
          }
        }
      }
    };
    f.close;
    ()
  };

  struct {
    import_modules = import_modules,
    impl_files = impl_files,
    flag_files = flag_files,
    declarations = declarations,
    trait_implementations = trait_implementations,
    functions = functions
  }
}

fn query_bpl_file(path: &stl::string) -> SourceFileQuery {
  let import_modules: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let impl_files: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let flag_files: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let declarations: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let trait_implementations: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let functions: stl::vector stl::string = stl::vector::mk [stl::string] ();

  let args: stl::vector stl::string = stl::vector::mk [stl::string] ();
  stl::vector::push_back [stl::string] (&args, "-format=flat".to_string);
  stl::vector::push_back [stl::string] (&args, *path);
  let res: (i64, stl::string) = bapel_parser::run args;
  if res.0 == 0 {
    let flat_text: stl::string = res.1;
    let iss: IStringStream = IStringStream::mk flat_text;
    let line: stl::string = "".to_string;
    for getline (&iss, &line) {
      if line.size > 0 {
        let import_pref: stl::string = "IMPORT ".to_string;
        let impl_pref: stl::string = "IMPL ".to_string;
        let flag_pref: stl::string = "FLAG ".to_string;
        let decl_pref: stl::string = "DECL ".to_string;
        let trait_impl_pref: stl::string = "TRAIT_IMPL ".to_string;
        let func_pref: stl::string = "FUNC ".to_string;

        if stl::string::starts_with (&line, &import_pref) {
          let sv: StringView = stl::string::view &line;
          StringView::remove_prefix (&sv, import_pref.size);
          stl::vector::push_back [stl::string] (&import_modules, StringView::to_string sv);
          ()
        } else if stl::string::starts_with (&line, &impl_pref) {
          let sv: StringView = stl::string::view &line;
          StringView::remove_prefix (&sv, impl_pref.size);
          stl::vector::push_back [stl::string] (&impl_files, StringView::to_string sv);
          ()
        } else if stl::string::starts_with (&line, &flag_pref) {
          let sv: StringView = stl::string::view &line;
          StringView::remove_prefix (&sv, flag_pref.size);
          stl::vector::push_back [stl::string] (&flag_files, StringView::to_string sv);
          ()
        } else if stl::string::starts_with (&line, &decl_pref) {
          let sv: StringView = stl::string::view &line;
          StringView::remove_prefix (&sv, decl_pref.size);
          let raw_str: stl::string = StringView::to_string sv;
          let unescaped: stl::string = replaceSeparator (raw_str, &"\\n".to_string, &"\n".to_string);
          stl::vector::push_back [stl::string] (&declarations, unescaped);
          ()
        } else if stl::string::starts_with (&line, &trait_impl_pref) {
          let sv: StringView = stl::string::view &line;
          StringView::remove_prefix (&sv, trait_impl_pref.size);
          let raw_str: stl::string = StringView::to_string sv;
          let unescaped: stl::string = replaceSeparator (raw_str, &"\\n".to_string, &"\n".to_string);
          stl::vector::push_back [stl::string] (&trait_implementations, unescaped);
          ()
        } else if stl::string::starts_with (&line, &func_pref) {
          let sv: StringView = stl::string::view &line;
          StringView::remove_prefix (&sv, func_pref.size);
          let raw_str: stl::string = StringView::to_string sv;
          let unescaped: stl::string = replaceSeparator (raw_str, &"\\n".to_string, &"\n".to_string);
          stl::vector::push_back [stl::string] (&functions, unescaped);
          ()
        } else {
          ()
        }
      }
    };
  } else {
    core::print [stl::string] (("Failed to parse file: ".to_string).concat path);
    core::print [stl::string] res.1;
    ()
  };

  struct {
    import_modules = import_modules,
    impl_files = impl_files,
    flag_files = flag_files,
    declarations = declarations,
    trait_implementations = trait_implementations,
    functions = functions
  }
}

fn query_source_file(path: &stl::string) -> SourceFileQuery {
  if fs::extension (*path) == ".bpl".to_string {
    return query_bpl_file path
  }
  query_annotation_file path
}

fn query_module_step(
    base_file: &stl::string,
    impl_files: &stl::vector stl::string,
    index: i64,
    import_modules: &stl::vector stl::string,
    flag_files: &stl::vector stl::string,
    declarations: &stl::vector stl::string,
    trait_implementations: &stl::vector stl::string,
    functions: &stl::vector stl::string) -> () {
  if index >= impl_files.size {
    return ()
  }
  let rel_impl: stl::string = impl_files.get index;
  let impl_file: stl::string = impl_filename (base_file, &rel_impl);
  let res: SourceFileQuery = query_source_file &impl_file;
  appendVectors (import_modules, &res.import_modules, 0);
  appendVectors (flag_files, &res.flag_files, 0);
  appendVectors (declarations, &res.declarations, 0);
  appendVectors (trait_implementations, &res.trait_implementations, 0);
  appendVectors (functions, &res.functions, 0);
  query_module_step (base_file, impl_files, index + 1, import_modules, flag_files, declarations, trait_implementations, functions)
}

fn query_module(finder: &ModuleFinder, mod_id: &stl::string) -> ModuleQuery {
  let base_file: stl::string = base_filename (finder, mod_id);
  let base_res: SourceFileQuery = query_bpl_file &base_file;

  let import_modules: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let impl_files: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let flag_files: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let declarations: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let trait_implementations: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let functions: stl::vector stl::string = stl::vector::mk [stl::string] ();

  appendVectors (&import_modules, &base_res.import_modules, 0);
  appendVectors (&impl_files, &base_res.impl_files, 0);
  appendVectors (&flag_files, &base_res.flag_files, 0);
  appendVectors (&declarations, &base_res.declarations, 0);
  appendVectors (&trait_implementations, &base_res.trait_implementations, 0);
  appendVectors (&functions, &base_res.functions, 0);

  query_module_step (&base_file, &impl_files, 0, &import_modules, &flag_files, &declarations, &trait_implementations, &functions);

  stl::vector::sort &import_modules;
  stl::vector::dedup &import_modules;

  stl::vector::sort &flag_files;
  stl::vector::dedup &flag_files;

  struct {
    import_modules = import_modules,
    impl_files = impl_files,
    flag_files = flag_files,
    declarations = declarations,
    trait_implementations = trait_implementations,
    functions = functions
  }
}

fn filter_exports_step(src: &stl::vector stl::string, dst: &stl::vector stl::string, index: i64, pref: &stl::string) -> () {
  if index >= src.size {
    return ()
  }
  let item: stl::string = src.get index;
  if stl::string::starts_with (&item, pref) {
    stl::vector::push_back [stl::string] (dst, item);
    ()
  };
  filter_exports_step (src, dst, index + 1, pref)
}

fn query_module_exports(finder: &ModuleFinder, mod_id: &stl::string) -> ModuleQuery {
  let mod_query: ModuleQuery = query_module (finder, mod_id);
  let exported_decls: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let exported_funcs: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let pref: stl::string = "export ".to_string;
  let pub_pref: stl::string = "pub ".to_string;
  filter_exports_step (&mod_query.declarations, &exported_decls, 0, &pref);
  filter_exports_step (&mod_query.functions, &exported_funcs, 0, &pub_pref);
  struct {
    import_modules = mod_query.import_modules,
    impl_files = mod_query.impl_files,
    flag_files = mod_query.flag_files,
    declarations = exported_decls,
    trait_implementations = mod_query.trait_implementations,
    functions = exported_funcs
  }
}

fn print_section_elems(v: &stl::vector stl::string, index: i64, quoted: bool) -> () {
  if index >= v.size {
    return ()
  }
  let item: stl::string = v.get index;
  if quoted {
    let q: stl::string = "\"".to_string;
    let s: stl::string = (q.concat &item).concat &q;
    core::print [stl::string] (("  ".to_string).concat &s);
    ()
  } else {
    core::print [stl::string] (("  ".to_string).concat &item);
    ()
  };
  print_section_elems (v, index + 1, quoted)
}

fn print_section(label: &stl::string, v: &stl::vector stl::string, quoted: bool, is_first: bool) -> bool {
  if v.size == 0 {
    return is_first
  }
  core::print [stl::string] ((*label).concat &" {".to_string);
  print_section_elems (v, 0, quoted);
  core::print [stl::string] "}".to_string;
  false
}

fn print_query(
    import_modules: &stl::vector stl::string,
    impl_files: &stl::vector stl::string,
    flag_files: &stl::vector stl::string,
    declarations: &stl::vector stl::string,
    trait_implementations: &stl::vector stl::string,
    functions: &stl::vector stl::string) -> () {
  let first: bool = true;
  first <- print_section (&"imports".to_string, import_modules, false, first);
  first <- print_section (&"impls".to_string, impl_files, true, first);
  first <- print_section (&"flags".to_string, flag_files, true, first);
  first <- print_section (&"decls".to_string, declarations, false, first);
  first <- print_section (&"trait impls".to_string, trait_implementations, false, first);
  first <- print_section (&"functions".to_string, functions, false, first);
  ()
}

fn parse_bool_str(s: &stl::string) -> bool {
  *s == "1".to_string
}

fn query_typechecked_module ['s: Region](session: &CompQuerier 's, path: &stl::string) -> QueryIrModule {
  let module_id: stl::string = "".to_string;
  let import_modules: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let impl_files: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let decls: stl::vector QueryIrDecl = stl::vector::mk [QueryIrDecl] ();
  let trait_impls: stl::vector QueryIrTraitImpl = stl::vector::mk [QueryIrTraitImpl] ();
  let functions: stl::vector QueryIrFunction = stl::vector::mk [QueryIrFunction] ();

  let args: stl::vector stl::string = stl::vector::mk [stl::string] ();
  stl::vector::push_back [stl::string] (&args, "-format=flat".to_string);
  stl::vector::push_back [stl::string] (&args, *path);
  let res: (i64, stl::string) = typechecker_run (session, args);
  if res.0 == 0 {
    let flat_text: stl::string = res.1;
    let iss: IStringStream = IStringStream::mk flat_text;
    let line: stl::string = "".to_string;
    for getline (&iss, &line) {
      if line.size > 0 {
        let mod_pref: stl::string = "MODULE ".to_string;
        let import_pref: stl::string = "IMPORT ".to_string;
        let impl_pref: stl::string = "IMPL ".to_string;
        let decl_pref: stl::string = "DECL_DEF ".to_string;
        let trait_pref: stl::string = "TRAIT_DEF ".to_string;
        let func_pref: stl::string = "FUNC_DEF ".to_string;

        if stl::string::starts_with (&line, &mod_pref) {
          let sv: StringView = stl::string::view &line;
          StringView::remove_prefix (&sv, mod_pref.size);
          module_id <- StringView::to_string sv;
          ()
        } else if stl::string::starts_with (&line, &import_pref) {
          let sv: StringView = stl::string::view &line;
          StringView::remove_prefix (&sv, import_pref.size);
          stl::vector::push_back [stl::string] (&import_modules, StringView::to_string sv);
          ()
        } else if stl::string::starts_with (&line, &impl_pref) {
          let sv: StringView = stl::string::view &line;
          StringView::remove_prefix (&sv, impl_pref.size);
          stl::vector::push_back [stl::string] (&impl_files, StringView::to_string sv);
          ()
        } else if stl::string::starts_with (&line, &decl_pref) {
          let line_iss: IStringStream = IStringStream::mk line;
          let tag: stl::string = "".to_string;
          let exp_str: stl::string = "".to_string;
          let d_id: stl::string = "".to_string;
          line_iss.read &tag;
          line_iss.read &exp_str;
          line_iss.read &d_id;
          let is_export: bool = parse_bool_str &exp_str;
          let decl_obj: QueryIrDecl = struct {
            id = d_id,
            is_export = is_export,
            decl_kind = d_id
          };
          stl::vector::push_back [QueryIrDecl] (&decls, decl_obj);
          ()
        } else if stl::string::starts_with (&line, &trait_pref) {
          let line_iss: IStringStream = IStringStream::mk line;
          let tag: stl::string = "".to_string;
          let t_name: stl::string = "".to_string;
          let tp_name: stl::string = "".to_string;
          line_iss.read &tag;
          line_iss.read &t_name;
          line_iss.read &tp_name;
          let empty_tps: stl::vector stl::string = stl::vector::mk [stl::string] ();
          let empty_methods: stl::vector stl::string = stl::vector::mk [stl::string] ();
          let trait_obj: QueryIrTraitImpl = struct {
            trait_name = t_name,
            type_name = tp_name,
            type_params = empty_tps,
            methods = empty_methods
          };
          stl::vector::push_back [QueryIrTraitImpl] (&trait_impls, trait_obj);
          ()
        } else if stl::string::starts_with (&line, &func_pref) {
          let line_iss: IStringStream = IStringStream::mk line;
          let tag: stl::string = "".to_string;
          let exp_str: stl::string = "".to_string;
          let f_name: stl::string = "".to_string;
          let ret_t: stl::string = "".to_string;
          line_iss.read &tag;
          line_iss.read &exp_str;
          line_iss.read &f_name;
          line_iss.read &ret_t;
          let prefix_len: i64 = func_pref.size + exp_str.size + 1 + f_name.size + 1 + ret_t.size + 1;
          let raw_body: stl::string = if line.size > prefix_len {
            let sv: StringView = stl::string::view &line;
            StringView::remove_prefix (&sv, prefix_len);
            StringView::to_string sv
          } else {
            "".to_string
          };
          let unescaped_body: stl::string = replaceSeparator (raw_body, &"\\n".to_string, &"\n".to_string);
          let empty_params: stl::vector stl::string = stl::vector::mk [stl::string] ();
          let empty_type_params: stl::vector stl::string = stl::vector::mk [stl::string] ();
          let is_export: bool = parse_bool_str &exp_str;
          let func_obj: QueryIrFunction = struct {
            name = f_name,
            ret_type = ret_t,
            params = empty_params,
            type_params = empty_type_params,
            body = unescaped_body,
            is_export = is_export
          };
          stl::vector::push_back [QueryIrFunction] (&functions, func_obj);
          ()
        } else {
          ()
        }
      }
    };
  } else {
    core::print [stl::string] (("Failed to typecheck file: ".to_string).concat path);
    core::print [stl::string] res.1;
    ()
  };

  struct {
    module_id = module_id,
    import_modules = import_modules,
    impl_files = impl_files,
    decls = decls,
    functions = functions,
    trait_impls = trait_impls
  }
}
