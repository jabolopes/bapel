implements bapel.compiler.comp

imports {
  bapel.core
  bapel.stl
  bapel.compiler.ir
}

type ParamInfo = struct {
  name: String,
  kind: IrKind
}

fn format_pos_comp(pos: &Pos) -> String {
  if (*pos).filename.empty () {
    return String::from_view "";
  }
  let s: String = String::from_view "in \"";
  s.append ((*pos).filename.view ());
  s.append "\" in ";
  if (*pos).begin_line == (*pos).end_line {
    s.append "line ";
    let ls: String = i64_to_string (*pos).begin_line;
    s.append (ls.view ());
  } else {
    s.append "lines ";
    let sl: String = i64_to_string (*pos).begin_line;
    s.append (sl.view ());
    s.append "-";
    let el: String = i64_to_string (*pos).end_line;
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

fn rewrite_type_self_rec(
  typ: &IrType,
  alias_id: &String,
  params: &Vector ParamInfo,
  self_var: &String,
  pos: &Pos
) -> Result IrType String {
  match (*typ).data {
    name_t n => {
      if n == *alias_id {
        if params.size () == 0 {
          let v: IrType = IrType::new_var (*self_var);
          return Result::ok [IrType, String] (set v { pos = (*typ).pos });
        }
        return Result::err [IrType, String] (non_regular_err (pos, alias_id));
      }
      Result::ok [IrType, String] (*typ)
    },
    app_t a => {
      let head: IrType = typ.app_fun ();
      let is_self_app: bool = match head.data {
        name_t n => n == *alias_id,
        _ => false
      };
      if is_self_app {
        let args: Vector IrType = typ.app_args ();
        let pn: i64 = params.size ();
        let an: i64 = args.size ();
        let matches: bool = an == pn;
        let i: i64 = 0;
        for i < an && matches {
          let arg: IrType = args.get i;
          let p: ParamInfo = params.get i;
          let ok: bool = match arg.data {
            var_t v => v == p.name,
            _ => false
          };
          if !ok { matches <- false; }
          i <- i + 1;
        }
        if matches {
          let v: IrType = IrType::new_var (*self_var);
          return Result::ok [IrType, String] (set v { pos = (*typ).pos });
        }
        return Result::err [IrType, String] (non_regular_err (pos, alias_id));
      }
      let r1: IrType = rewrite_type_self_rec (a.fun.get (), alias_id, params, self_var, pos)?;
      let r2: IrType = rewrite_type_self_rec (a.arg.get (), alias_id, params, self_var, pos)?;
      let res: IrType = IrType::new_app (r1, r2);
      Result::ok [IrType, String] (set res { pos = (*typ).pos })
    },
    array_t arr => {
      let r: IrType = rewrite_type_self_rec (arr.elem.get (), alias_id, params, self_var, pos)?;
      let res: IrType = IrType::new_array (r, arr.size);
      Result::ok [IrType, String] (set res { pos = (*typ).pos })
    },
    fun_t f => {
      let r1: IrType = rewrite_type_self_rec (f.arg.get (), alias_id, params, self_var, pos)?;
      let r2: IrType = rewrite_type_self_rec (f.ret.get (), alias_id, params, self_var, pos)?;
      let res: IrType = IrType::new_fun (r1, r2);
      Result::ok [IrType, String] (set res { pos = (*typ).pos })
    },
    forall_t fa => {
      let new_bounds: Vector IrType = Vector::mk [IrType] ();
      let bn: i64 = fa.param.bounds.size ();
      let bi: i64 = 0;
      for bi < bn {
        let b: IrType = fa.param.bounds.get bi;
        new_bounds.push_back (rewrite_type_self_rec (&b, alias_id, params, self_var, pos)?);
        bi <- bi + 1;
      }
      let rbody: IrType = rewrite_type_self_rec (fa.body.get (), alias_id, params, self_var, pos)?;
      let np: TypeParam IrType = struct {
        var = fa.param.var,
        kind = fa.param.kind,
        bounds = new_bounds
      };
      let res: IrType = IrType::new_forall (np, rbody);
      Result::ok [IrType, String] (set res { pos = (*typ).pos })
    },
    lambda_t l => {
      let r: IrType = rewrite_type_self_rec (l.body.get (), alias_id, params, self_var, pos)?;
      let res: IrType = IrType::new_lambda (l.var, l.kind, r);
      Result::ok [IrType, String] (set res { pos = (*typ).pos })
    },
    mu_t m => {
      let r: IrType = rewrite_type_self_rec (m.body.get (), alias_id, params, self_var, pos)?;
      let res: IrType = IrType::new_mu (m.var, m.kind, r);
      Result::ok [IrType, String] (set res { pos = (*typ).pos })
    },
    struct_t fields => {
      let new_fields: Vector (NamedType IrType) = Vector::mk [NamedType IrType] ();
      let n: i64 = fields.size ();
      let i: i64 = 0;
      for i < n {
        let f: NamedType IrType = fields.get i;
        let rf: IrType = rewrite_type_self_rec (f.typ.get (), alias_id, params, self_var, pos)?;
        new_fields.push_back (struct { id = f.id, typ = SharedPtr::make_shared [IrType] rf });
        i <- i + 1;
      }
      let res: IrType = IrType::new_struct new_fields;
      Result::ok [IrType, String] (set res { pos = (*typ).pos })
    },
    tuple_t elems => {
      let new_elems: Vector IrType = Vector::mk [IrType] ();
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrType = elems.get i;
        new_elems.push_back (rewrite_type_self_rec (&e, alias_id, params, self_var, pos)?);
        i <- i + 1;
      }
      let res: IrType = IrType::new_tuple new_elems;
      Result::ok [IrType, String] (set res { pos = (*typ).pos })
    },
    variant_t tags => {
      let new_tags: Vector (NamedType IrType) = Vector::mk [NamedType IrType] ();
      let n: i64 = tags.size ();
      let i: i64 = 0;
      for i < n {
        let tag: NamedType IrType = tags.get i;
        let rt: IrType = rewrite_type_self_rec (tag.typ.get (), alias_id, params, self_var, pos)?;
        new_tags.push_back (struct { id = tag.id, typ = SharedPtr::make_shared [IrType] rt });
        i <- i + 1;
      }
      let res: IrType = IrType::new_variant new_tags;
      Result::ok [IrType, String] (set res { pos = (*typ).pos })
    },
    _ => Result::ok [IrType, String] (*typ)
  }
}

fn rewrite_single_decl(d: &IrDecl) -> Result IrDecl String {
  match (*d).data {
    alias_decl ad => {
      let params: Vector ParamInfo = Vector::mk [ParamInfo] ();
      let cur: IrType = ad.typ;
      let peeling: bool = true;
      for peeling {
        match cur.data {
          lambda_t l => {
            params.push_back (struct { name = l.var, kind = l.kind });
            cur <- *(l.body.get ());
            ()
          },
          _ => {
            peeling <- false;
            ()
          }
        }
      }

      let names: Set String = Set::mk [String] ();
      cur.get_free_names (&names);
      if !(names.contains (&(ad.id))) {
        return Result::ok [IrDecl, String] (*d);
      }

      let bound: Vector String = Vector::mk [String] ();
      let used: Set String = Set::mk [String] ();
      cur.collect_free_vars (&bound, &used);
      let pn: i64 = params.size ();
      let pi: i64 = 0;
      for pi < pn {
        let p: ParamInfo = params.get pi;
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

      let r: IrType = rewrite_type_self_rec (&cur, &(ad.id), &params, &self_var, &((*d).pos))?;

      let result: IrType = IrType::new_mu (self_var, IrKind::new_type (), r);
      let ri: i64 = pn - 1;
      for ri >= 0 {
        let p: ParamInfo = params.get ri;
        result <- IrType::new_lambda (p.name, p.kind, result);
        ri <- ri - 1;
      }
      let new_d: IrDecl = IrDecl::new_alias (ad.id, ad.kind, result, (*d).export_flag);
      Result::ok [IrDecl, String] (set new_d { pos = (*d).pos })
    },
    _ => Result::ok [IrDecl, String] (*d)
  }
}

fn rewrite_self_recursive_decls_res(decls: &Vector IrDecl) -> Result (Vector IrDecl) String {
  let out: Vector IrDecl = Vector::mk [IrDecl] ();
  let n: i64 = decls.size ();
  let i: i64 = 0;
  for i < n {
    let d: IrDecl = decls.get i;
    out.push_back (rewrite_single_decl (&d)?);
    i <- i + 1;
  }
  Result::ok [Vector IrDecl, String] out
}

pub fn rewrite_self_recursive_decls(decls: &Vector IrDecl) -> (Optional String, Vector IrDecl) {
  match rewrite_self_recursive_decls_res decls {
    ok out => (Optional::none [String] (), out),
    err msg => (Optional::make_optional [String] msg, Vector::mk [IrDecl] ())
  }
}

fn rewrite_self_recursive_module_res(mod_in: &IrModule) -> Result IrModule String {
  let new_imp: Vector IrDecl = rewrite_self_recursive_decls_res (&((*mod_in).import_decls))?;

  let new_files: Vector IrFile = Vector::mk [IrFile] ();
  let fn_len: i64 = (*mod_in).files.size ();
  let fi: i64 = 0;
  for fi < fn_len {
    let f: IrFile = (*mod_in).files.get fi;
    let rf: Vector IrDecl = rewrite_self_recursive_decls_res (&(f.decls))?;
    new_files.push_back (set f { decls = rf });
    fi <- fi + 1;
  }

  Result::ok [IrModule, String] (set (*mod_in) {
    import_decls = new_imp,
    files = new_files
  })
}

pub fn rewrite_self_recursive_module(mod_in: &IrModule) -> (Optional String, IrModule) {
  match rewrite_self_recursive_module_res mod_in {
    ok m => (Optional::none [String] (), m),
    err msg => (Optional::make_optional [String] msg, *mod_in)
  }
}
