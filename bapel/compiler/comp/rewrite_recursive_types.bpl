implements bapel.compiler.comp

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}

type ParamInfo ['m: Region] = struct {
  name: String 'm,
  kind: IrKind 'm
}

fn format_pos_comp ['m: Region](reg: RegionHandle 'm, pos: &Pos) -> String 'm {
  if pos.filename.empty () {
    return String::from_view (reg, "");
  }
  let s: StringBuilder 'm = StringBuilder::mk reg;
  s.append "in \"";
  s.append (pos.filename.view ());
  s.append "\" in ";
  if pos.begin_line == pos.end_line {
    s.append "line ";
    let ls: stl::string = i64_to_string pos.begin_line;
    s.append (ls.view ());
    ()
  } else {
    s.append "lines ";
    let sl: stl::string = i64_to_string pos.begin_line;
    s.append (sl.view ());
    s.append "-";
    let el: stl::string = i64_to_string pos.end_line;
    s.append (el.view ());
    ()
  }
  s.freeze ()
}

fn non_regular_err ['m: Region](reg: RegionHandle 'm, pos: &Pos, alias_id: &String 'm) -> String 'm {
  let err: StringBuilder 'm = StringBuilder::mk reg;
  let fp: String 'm = format_pos_comp (reg, pos);
  err.append (fp.view ());
  err.append ": non-regular recursive type \"";
  err.append (alias_id.view ());
  err.append "\": recursive occurrences must match the declared type parameters";
  err.freeze ()
}

scope ['m: Region](mod_reg: RegionHandle 'm) {
fn rewrite_type_self_rec(
  typ: &IrType 'm,
  alias_id: &String 'm,
  params: &Vec 'm (ParamInfo 'm),
  self_var: &String 'm,
  pos: &Pos
) -> Result (IrType 'm) (String 'm) {
  match typ.data {
    name_t n => {
      if n == *alias_id {
        if params.size () == 0 {
          let v: IrType 'm = IrType::new_var (*self_var);
          v.pos <- typ.pos;
          return Result::ok [IrType 'm, String 'm] v;
        }
        return Result::err [IrType 'm, String 'm] (non_regular_err (mod_reg, pos, alias_id));
      }
      Result::ok [IrType 'm, String 'm] (*typ)
    },
    app_t a => {
      let head: IrType 'm = typ.app_fun ();
      let is_self_app: bool = match head.data {
        name_t n => n == *alias_id,
        _ => false
      };
      if is_self_app {
        let args: Vec 'm (IrType 'm) = typ.app_args mod_reg;
        let pn: i64 = params.size ();
        let an: i64 = args.size ();
        let matches: bool = an == pn;
        let i: i64 = 0;
        for i < an && matches {
          let arg: IrType 'm = args.get i;
          let p: ParamInfo 'm = params.get i;
          let ok: bool = match arg.data {
            var_t v => v == p.name,
            _ => false
          };
          if !ok { matches <- false; }
          i <- i + 1;
        }
        if matches {
          let v: IrType 'm = IrType::new_var (*self_var);
          v.pos <- typ.pos;
          return Result::ok [IrType 'm, String 'm] v;
        }
        return Result::err [IrType 'm, String 'm] (non_regular_err (mod_reg, pos, alias_id));
      }
      let r1: IrType 'm = rewrite_type_self_rec (mod_reg, a.fun.as_raw (), alias_id, params, self_var, pos)?;
      let r2: IrType 'm = rewrite_type_self_rec (mod_reg, a.arg.as_raw (), alias_id, params, self_var, pos)?;
      let res: IrType 'm = IrType::new_app (mod_reg, r1, r2);
      res.pos <- typ.pos;
      Result::ok [IrType 'm, String 'm] res
    },
    array_t arr => {
      let r: IrType 'm = rewrite_type_self_rec (mod_reg, arr.elem.as_raw (), alias_id, params, self_var, pos)?;
      let res: IrType 'm = IrType::new_array (mod_reg, r, arr.size);
      res.pos <- typ.pos;
      Result::ok [IrType 'm, String 'm] res
    },
    fun_t f => {
      let r1: IrType 'm = rewrite_type_self_rec (mod_reg, f.arg.as_raw (), alias_id, params, self_var, pos)?;
      let r2: IrType 'm = rewrite_type_self_rec (mod_reg, f.ret.as_raw (), alias_id, params, self_var, pos)?;
      let res: IrType 'm = IrType::new_fun (mod_reg, r1, r2);
      res.pos <- typ.pos;
      Result::ok [IrType 'm, String 'm] res
    },
    forall_t fa => {
      let new_bounds: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] mod_reg;
      let bn: i64 = fa.param.bounds.size ();
      let bi: i64 = 0;
      for bi < bn {
        let b: IrType 'm = fa.param.bounds.get bi;
        new_bounds.push (rewrite_type_self_rec (mod_reg, &b, alias_id, params, self_var, pos)?);
        bi <- bi + 1;
      }
      let rbody: IrType 'm = rewrite_type_self_rec (mod_reg, fa.body.as_raw (), alias_id, params, self_var, pos)?;
      let np: TypeParam 'm (IrType 'm) = struct {
        var = fa.param.var,
        kind = fa.param.kind,
        bounds = new_bounds
      };
      let res: IrType 'm = IrType::new_forall (mod_reg, np, rbody);
      res.pos <- typ.pos;
      Result::ok [IrType 'm, String 'm] res
    },
    lambda_t l => {
      let r: IrType 'm = rewrite_type_self_rec (mod_reg, l.body.as_raw (), alias_id, params, self_var, pos)?;
      let res: IrType 'm = IrType::new_lambda (mod_reg, l.var, l.kind, r);
      res.pos <- typ.pos;
      Result::ok [IrType 'm, String 'm] res
    },
    mu_t m => {
      let r: IrType 'm = rewrite_type_self_rec (mod_reg, m.body.as_raw (), alias_id, params, self_var, pos)?;
      let res: IrType 'm = IrType::new_mu (mod_reg, m.var, m.kind, r);
      res.pos <- typ.pos;
      Result::ok [IrType 'm, String 'm] res
    },
    struct_t fields => {
      let new_fields: Vec 'm (NamedType 'm (IrType 'm)) = Vec::mk ['m, NamedType 'm (IrType 'm)] mod_reg;
      let n: i64 = fields.size ();
      let i: i64 = 0;
      for i < n {
        let f: NamedType 'm (IrType 'm) = fields.get i;
        let rf: IrType 'm = rewrite_type_self_rec (mod_reg, f.typ.as_raw (), alias_id, params, self_var, pos)?;
        new_fields.push (struct { id = f.id, typ = mod_reg.alloc rf });
        i <- i + 1;
      }
      let res: IrType 'm = IrType::new_struct new_fields;
      res.pos <- typ.pos;
      Result::ok [IrType 'm, String 'm] res
    },
    tuple_t elems => {
      let new_elems: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] mod_reg;
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrType 'm = elems.get i;
        new_elems.push (rewrite_type_self_rec (mod_reg, &e, alias_id, params, self_var, pos)?);
        i <- i + 1;
      }
      let res: IrType 'm = IrType::new_tuple new_elems;
      res.pos <- typ.pos;
      Result::ok [IrType 'm, String 'm] res
    },
    variant_t tags => {
      let new_tags: Vec 'm (NamedType 'm (IrType 'm)) = Vec::mk ['m, NamedType 'm (IrType 'm)] mod_reg;
      let n: i64 = tags.size ();
      let i: i64 = 0;
      for i < n {
        let tag: NamedType 'm (IrType 'm) = tags.get i;
        let rt: IrType 'm = rewrite_type_self_rec (mod_reg, tag.typ.as_raw (), alias_id, params, self_var, pos)?;
        new_tags.push (struct { id = tag.id, typ = mod_reg.alloc rt });
        i <- i + 1;
      }
      let res: IrType 'm = IrType::new_variant new_tags;
      res.pos <- typ.pos;
      Result::ok [IrType 'm, String 'm] res
    },
    _ => Result::ok [IrType 'm, String 'm] (*typ)
  }
}

fn rewrite_single_decl(d: &IrDecl 'm) -> Result (IrDecl 'm) (String 'm) {
  match d.data {
    alias_decl ad => {
      let params: Vec 'm (ParamInfo 'm) = Vec::mk ['m, ParamInfo 'm] mod_reg;
      let cur: IrType 'm = ad.typ;
      let peeling: bool = true;
      for peeling {
        match cur.data {
          lambda_t l => {
            params.push (struct { name = l.var, kind = l.kind });
            cur <- *(l.body.as_raw ());
          },
          _ => {
            peeling <- false;
          }
        }
      }

      let names: Set 'm (String 'm) = Set::mk ['m, String 'm] mod_reg;
      cur.get_free_names (&names);
      if !(names.contains (&(ad.id))) {
        return Result::ok [IrDecl 'm, String 'm] (*d);
      }

      let bound: Vec 'm (String 'm) = Vec::mk ['m, String 'm] mod_reg;
      let used: Set 'm (String 'm) = Set::mk ['m, String 'm] mod_reg;
      cur.collect_free_vars (&bound, &used);
      let pn: i64 = params.size ();
      let pi: i64 = 0;
      for pi < pn {
        let p: ParamInfo 'm = params.get pi;
        used.insert p.name;
        pi <- pi + 1;
      }

      let self_var: String 'm = String::from_view (mod_reg, "self");
      let idx: i64 = 0;
      for used.contains (&self_var) {
        let sb: StringBuilder 'm = StringBuilder::mk mod_reg;
        sb.append "self";
        let is_str: stl::string = i64_to_string idx;
        sb.append (is_str.view ());
        self_var <- sb.freeze ();
        idx <- idx + 1;
      }

      let r: IrType 'm = rewrite_type_self_rec (mod_reg, &cur, &(ad.id), &params, &self_var, &(d.pos))?;

      let result: IrType 'm = IrType::new_mu (mod_reg, self_var, IrKind::new_type (), r);
      let ri: i64 = pn - 1;
      for ri >= 0 {
        let p: ParamInfo 'm = params.get ri;
        result <- IrType::new_lambda (mod_reg, p.name, p.kind, result);
        ri <- ri - 1;
      }
      let new_d: IrDecl 'm = IrDecl::new_alias (ad.id, ad.kind, result, d.export_flag);
      new_d.pos <- d.pos;
      Result::ok [IrDecl 'm, String 'm] new_d
    },
    _ => Result::ok [IrDecl 'm, String 'm] (*d)
  }
}

fn rewrite_self_recursive_decls_res(decls: &Vec 'm (IrDecl 'm)) -> Result (Vec 'm (IrDecl 'm)) (String 'm) {
  let out: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
  let n: i64 = decls.size ();
  let i: i64 = 0;
  for i < n {
    let d: IrDecl 'm = decls.get i;
    out.push (rewrite_single_decl (mod_reg, &d)?);
    i <- i + 1;
  }
  Result::ok [Vec 'm (IrDecl 'm), String 'm] out
}

pub fn rewrite_self_recursive_decls(decls: &Vec 'm (IrDecl 'm)) -> (Optional stl::string, Vec 'm (IrDecl 'm)) {
  match rewrite_self_recursive_decls_res (mod_reg, decls) {
    ok out => (Optional::none [stl::string] (), out),
    err msg => (Optional::make_optional [stl::string] (stl::string::from_view (msg.view ())), Vec::mk ['m, IrDecl 'm] mod_reg)
  }
}

fn rewrite_self_recursive_module_res(mod_in: &IrModule 'm) -> Result (IrModule 'm) (String 'm) {
  let new_imp: Vec 'm (IrDecl 'm) = rewrite_self_recursive_decls_res (mod_reg, &(mod_in.import_decls))?;

  let new_files: Vec 'm (IrFile 'm) = Vec::mk ['m, IrFile 'm] mod_reg;
  let fn_len: i64 = mod_in.files.size ();
  let fi: i64 = 0;
  for fi < fn_len {
    let f: IrFile 'm = mod_in.files.get fi;
    let rf: Vec 'm (IrDecl 'm) = rewrite_self_recursive_decls_res (mod_reg, &(f.decls))?;
    f.decls <- rf;
    new_files.push f;
    fi <- fi + 1;
  }

  let out_mod: IrModule 'm = *mod_in;
  out_mod.import_decls <- new_imp;
  out_mod.files <- new_files;
  Result::ok [IrModule 'm, String 'm] out_mod
}

pub fn rewrite_self_recursive_module(mod_in: &IrModule 'm) -> (Optional stl::string, IrModule 'm) {
  match rewrite_self_recursive_module_res (mod_reg, mod_in) {
    ok m => (Optional::none [stl::string] (), m),
    err msg => (Optional::make_optional [stl::string] (stl::string::from_view (msg.view ())), *mod_in)
  }
}
}
