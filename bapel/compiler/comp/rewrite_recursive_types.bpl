implements bapel.compiler.comp

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}

type ParamInfo ['m: Region] = struct {
  name: String,
  kind: IrKind 'm
}

fn format_pos_comp(pos: &Pos) -> String {
  if pos.filename.empty () {
    return String::from_view "";
  }
  let s: String = String::from_view "in \"";
  s.append (pos.filename.view ());
  s.append "\" in ";
  if pos.begin_line == pos.end_line {
    s.append "line ";
    let ls: String = i64_to_string pos.begin_line;
    s.append (ls.view ());
  } else {
    s.append "lines ";
    let sl: String = i64_to_string pos.begin_line;
    s.append (sl.view ());
    s.append "-";
    let el: String = i64_to_string pos.end_line;
    s.append (el.view ());
  }
  s
}

fn non_regular_err(pos: &Pos, alias_id: &String) -> String {
  let err: String = format_pos_comp pos;
  err.append ": non-regular recursive type \"";
  err.append (alias_id.view ());
  err.append "\": recursive occurrences must match the declared type parameters";
  err
}

scope ['m: Region](mod_reg: RegionHandle 'm) {
fn rewrite_type_self_rec(
  typ: &IrType 'm,
  alias_id: &String,
  params: &Vector (ParamInfo 'm),
  self_var: &String,
  pos: &Pos
) -> Result (IrType 'm) String {
  match typ.data {
    name_t n => {
      if n == *alias_id {
        if params.size () == 0 {
          let v: IrType 'm = IrType::new_var (*self_var);
          v.pos <- typ.pos;
          return Result::ok [IrType 'm, String] v;
        }
        return Result::err [IrType 'm, String] (non_regular_err (pos, alias_id));
      }
      Result::ok [IrType 'm, String] (*typ)
    },
    app_t a => {
      let head: IrType 'm = typ.app_fun ();
      let is_self_app: bool = match head.data {
        name_t n => n == *alias_id,
        _ => false
      };
      if is_self_app {
        let args: Vector (IrType 'm) = typ.app_args ();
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
          return Result::ok [IrType 'm, String] v;
        }
        return Result::err [IrType 'm, String] (non_regular_err (pos, alias_id));
      }
      let r1: IrType 'm = rewrite_type_self_rec (mod_reg, a.fun.as_raw (), alias_id, params, self_var, pos)?;
      let r2: IrType 'm = rewrite_type_self_rec (mod_reg, a.arg.as_raw (), alias_id, params, self_var, pos)?;
      let res: IrType 'm = IrType::new_app (mod_reg, r1, r2);
      res.pos <- typ.pos;
      Result::ok [IrType 'm, String] res
    },
    array_t arr => {
      let r: IrType 'm = rewrite_type_self_rec (mod_reg, arr.elem.as_raw (), alias_id, params, self_var, pos)?;
      let res: IrType 'm = IrType::new_array (mod_reg, r, arr.size);
      res.pos <- typ.pos;
      Result::ok [IrType 'm, String] res
    },
    fun_t f => {
      let r1: IrType 'm = rewrite_type_self_rec (mod_reg, f.arg.as_raw (), alias_id, params, self_var, pos)?;
      let r2: IrType 'm = rewrite_type_self_rec (mod_reg, f.ret.as_raw (), alias_id, params, self_var, pos)?;
      let res: IrType 'm = IrType::new_fun (mod_reg, r1, r2);
      res.pos <- typ.pos;
      Result::ok [IrType 'm, String] res
    },
    forall_t fa => {
      let new_bounds: Vector (IrType 'm) = Vector::mk [IrType 'm] ();
      let bn: i64 = fa.param.bounds.size ();
      let bi: i64 = 0;
      for bi < bn {
        let b: IrType 'm = fa.param.bounds.get bi;
        new_bounds.push_back (rewrite_type_self_rec (mod_reg, &b, alias_id, params, self_var, pos)?);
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
      Result::ok [IrType 'm, String] res
    },
    lambda_t l => {
      let r: IrType 'm = rewrite_type_self_rec (mod_reg, l.body.as_raw (), alias_id, params, self_var, pos)?;
      let res: IrType 'm = IrType::new_lambda (mod_reg, l.var, l.kind, r);
      res.pos <- typ.pos;
      Result::ok [IrType 'm, String] res
    },
    mu_t m => {
      let r: IrType 'm = rewrite_type_self_rec (mod_reg, m.body.as_raw (), alias_id, params, self_var, pos)?;
      let res: IrType 'm = IrType::new_mu (mod_reg, m.var, m.kind, r);
      res.pos <- typ.pos;
      Result::ok [IrType 'm, String] res
    },
    struct_t fields => {
      let new_fields: Vector (NamedType 'm (IrType 'm)) = Vector::mk [NamedType 'm (IrType 'm)] ();
      let n: i64 = fields.size ();
      let i: i64 = 0;
      for i < n {
        let f: NamedType 'm (IrType 'm) = fields.get i;
        let rf: IrType 'm = rewrite_type_self_rec (mod_reg, f.typ.as_raw (), alias_id, params, self_var, pos)?;
        new_fields.push_back (struct { id = f.id, typ = mod_reg.alloc rf });
        i <- i + 1;
      }
      let res: IrType 'm = IrType::new_struct new_fields;
      res.pos <- typ.pos;
      Result::ok [IrType 'm, String] res
    },
    tuple_t elems => {
      let new_elems: Vector (IrType 'm) = Vector::mk [IrType 'm] ();
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrType 'm = elems.get i;
        new_elems.push_back (rewrite_type_self_rec (mod_reg, &e, alias_id, params, self_var, pos)?);
        i <- i + 1;
      }
      let res: IrType 'm = IrType::new_tuple new_elems;
      res.pos <- typ.pos;
      Result::ok [IrType 'm, String] res
    },
    variant_t tags => {
      let new_tags: Vector (NamedType 'm (IrType 'm)) = Vector::mk [NamedType 'm (IrType 'm)] ();
      let n: i64 = tags.size ();
      let i: i64 = 0;
      for i < n {
        let tag: NamedType 'm (IrType 'm) = tags.get i;
        let rt: IrType 'm = rewrite_type_self_rec (mod_reg, tag.typ.as_raw (), alias_id, params, self_var, pos)?;
        new_tags.push_back (struct { id = tag.id, typ = mod_reg.alloc rt });
        i <- i + 1;
      }
      let res: IrType 'm = IrType::new_variant new_tags;
      res.pos <- typ.pos;
      Result::ok [IrType 'm, String] res
    },
    _ => Result::ok [IrType 'm, String] (*typ)
  }
}

fn rewrite_single_decl(d: &IrDecl 'm) -> Result (IrDecl 'm) String {
  match d.data {
    alias_decl ad => {
      let params: Vector (ParamInfo 'm) = Vector::mk [ParamInfo 'm] ();
      let cur: IrType 'm = ad.typ;
      let peeling: bool = true;
      for peeling {
        match cur.data {
          lambda_t l => {
            params.push_back (struct { name = l.var, kind = l.kind });
            cur <- *(l.body.as_raw ());
          },
          _ => {
            peeling <- false;
          }
        }
      }

      let names: Set String = Set::mk [String] ();
      cur.get_free_names (&names);
      if !(names.contains (&(ad.id))) {
        return Result::ok [IrDecl 'm, String] (*d);
      }

      let bound: Vector String = Vector::mk [String] ();
      let used: Set String = Set::mk [String] ();
      cur.collect_free_vars (&bound, &used);
      let pn: i64 = params.size ();
      let pi: i64 = 0;
      for pi < pn {
        let p: ParamInfo 'm = params.get pi;
        used.insert p.name;
        pi <- pi + 1;
      }

      let self_var: String = String::from_view "self";
      let idx: i64 = 0;
      for used.contains (&self_var) {
        let cand: String = String::from_view "self";
        let is_str: String = i64_to_string idx;
        cand.append (is_str.view ());
        self_var <- cand;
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
      Result::ok [IrDecl 'm, String] new_d
    },
    _ => Result::ok [IrDecl 'm, String] (*d)
  }
}

fn rewrite_self_recursive_decls_res(decls: &Vector (IrDecl 'm)) -> Result (Vector (IrDecl 'm)) String {
  let out: Vector (IrDecl 'm) = Vector::mk [IrDecl 'm] ();
  let n: i64 = decls.size ();
  let i: i64 = 0;
  for i < n {
    let d: IrDecl 'm = decls.get i;
    out.push_back (rewrite_single_decl (mod_reg, &d)?);
    i <- i + 1;
  }
  Result::ok [Vector (IrDecl 'm), String] out
}

pub fn rewrite_self_recursive_decls(decls: &Vector (IrDecl 'm)) -> (Optional String, Vector (IrDecl 'm)) {
  match rewrite_self_recursive_decls_res (mod_reg, decls) {
    ok out => (Optional::none [String] (), out),
    err msg => (Optional::make_optional [String] msg, Vector::mk [IrDecl 'm] ())
  }
}

fn rewrite_self_recursive_module_res(mod_in: &IrModule 'm) -> Result (IrModule 'm) String {
  let new_imp: Vector (IrDecl 'm) = rewrite_self_recursive_decls_res (mod_reg, &(mod_in.import_decls))?;

  let new_files: Vector (IrFile 'm) = Vector::mk [IrFile 'm] ();
  let fn_len: i64 = mod_in.files.size ();
  let fi: i64 = 0;
  for fi < fn_len {
    let f: IrFile 'm = mod_in.files.get fi;
    let rf: Vector (IrDecl 'm) = rewrite_self_recursive_decls_res (mod_reg, &(f.decls))?;
    f.decls <- rf;
    new_files.push_back f;
    fi <- fi + 1;
  }

  let out_mod: IrModule 'm = *mod_in;
  out_mod.import_decls <- new_imp;
  out_mod.files <- new_files;
  Result::ok [IrModule 'm, String] out_mod
}

pub fn rewrite_self_recursive_module(mod_in: &IrModule 'm) -> (Optional String, IrModule 'm) {
  match rewrite_self_recursive_module_res (mod_reg, mod_in) {
    ok m => (Optional::none [String] (), m),
    err msg => (Optional::make_optional [String] msg, *mod_in)
  }
}
}
