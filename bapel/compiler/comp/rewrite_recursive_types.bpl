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
) -> (Optional String, IrType) {
  match (*typ).data {
    name_t n => {
      if n == *alias_id {
        if params.size () == 0 {
          let v: IrType = IrType::new_var (*self_var);
          return (Optional::none [String] (), set v { pos = (*typ).pos });
        }
        return (Optional::make_optional [String] (non_regular_err (pos, alias_id)), *typ);
      }
      (Optional::none [String] (), *typ)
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
          return (Optional::none [String] (), set v { pos = (*typ).pos });
        }
        return (Optional::make_optional [String] (non_regular_err (pos, alias_id)), *typ);
      }
      let r1: (Optional String, IrType) = rewrite_type_self_rec (a.fun.get (), alias_id, params, self_var, pos);
      if r1.0.has_value () { return r1; }
      let r2: (Optional String, IrType) = rewrite_type_self_rec (a.arg.get (), alias_id, params, self_var, pos);
      if r2.0.has_value () { return r2; }
      let res: IrType = IrType::new_app (r1.1, r2.1);
      (Optional::none [String] (), set res { pos = (*typ).pos })
    },
    array_t arr => {
      let r: (Optional String, IrType) = rewrite_type_self_rec (arr.elem.get (), alias_id, params, self_var, pos);
      if r.0.has_value () { return r; }
      let res: IrType = IrType::new_array (r.1, arr.size);
      (Optional::none [String] (), set res { pos = (*typ).pos })
    },
    fun_t f => {
      let r1: (Optional String, IrType) = rewrite_type_self_rec (f.arg.get (), alias_id, params, self_var, pos);
      if r1.0.has_value () { return r1; }
      let r2: (Optional String, IrType) = rewrite_type_self_rec (f.ret.get (), alias_id, params, self_var, pos);
      if r2.0.has_value () { return r2; }
      let res: IrType = IrType::new_fun (r1.1, r2.1);
      (Optional::none [String] (), set res { pos = (*typ).pos })
    },
    forall_t fa => {
      let new_bounds: Vector IrType = Vector::mk [IrType] ();
      let bn: i64 = fa.param.bounds.size ();
      let bi: i64 = 0;
      let err: Optional String = Optional::none [String] ();
      for bi < bn && !(err.has_value ()) {
        let b: IrType = fa.param.bounds.get bi;
        let rb: (Optional String, IrType) = rewrite_type_self_rec (&b, alias_id, params, self_var, pos);
        if rb.0.has_value () {
          err <- rb.0;
        } else {
          new_bounds.push_back rb.1;
        }
        bi <- bi + 1;
      }
      if err.has_value () { return (err, *typ); }
      let rbody: (Optional String, IrType) = rewrite_type_self_rec (fa.body.get (), alias_id, params, self_var, pos);
      if rbody.0.has_value () { return rbody; }
      let np: TypeParam IrType = struct {
        var = fa.param.var,
        kind = fa.param.kind,
        bounds = new_bounds
      };
      let res: IrType = IrType::new_forall (np, rbody.1);
      (Optional::none [String] (), set res { pos = (*typ).pos })
    },
    lambda_t l => {
      let r: (Optional String, IrType) = rewrite_type_self_rec (l.body.get (), alias_id, params, self_var, pos);
      if r.0.has_value () { return r; }
      let res: IrType = IrType::new_lambda (l.var, l.kind, r.1);
      (Optional::none [String] (), set res { pos = (*typ).pos })
    },
    mu_t m => {
      let r: (Optional String, IrType) = rewrite_type_self_rec (m.body.get (), alias_id, params, self_var, pos);
      if r.0.has_value () { return r; }
      let res: IrType = IrType::new_mu (m.var, m.kind, r.1);
      (Optional::none [String] (), set res { pos = (*typ).pos })
    },
    struct_t fields => {
      let new_fields: Vector (NamedType IrType) = Vector::mk [NamedType IrType] ();
      let n: i64 = fields.size ();
      let i: i64 = 0;
      let err: Optional String = Optional::none [String] ();
      for i < n && !(err.has_value ()) {
        let f: NamedType IrType = fields.get i;
        let rf: (Optional String, IrType) = rewrite_type_self_rec (f.typ.get (), alias_id, params, self_var, pos);
        if rf.0.has_value () {
          err <- rf.0;
        } else {
          new_fields.push_back (struct { id = f.id, typ = SharedPtr::make_shared [IrType] rf.1 });
        }
        i <- i + 1;
      }
      if err.has_value () { return (err, *typ); }
      let res: IrType = IrType::new_struct new_fields;
      (Optional::none [String] (), set res { pos = (*typ).pos })
    },
    tuple_t elems => {
      let new_elems: Vector IrType = Vector::mk [IrType] ();
      let n: i64 = elems.size ();
      let i: i64 = 0;
      let err: Optional String = Optional::none [String] ();
      for i < n && !(err.has_value ()) {
        let e: IrType = elems.get i;
        let re: (Optional String, IrType) = rewrite_type_self_rec (&e, alias_id, params, self_var, pos);
        if re.0.has_value () {
          err <- re.0;
        } else {
          new_elems.push_back re.1;
        }
        i <- i + 1;
      }
      if err.has_value () { return (err, *typ); }
      let res: IrType = IrType::new_tuple new_elems;
      (Optional::none [String] (), set res { pos = (*typ).pos })
    },
    variant_t tags => {
      let new_tags: Vector (NamedType IrType) = Vector::mk [NamedType IrType] ();
      let n: i64 = tags.size ();
      let i: i64 = 0;
      let err: Optional String = Optional::none [String] ();
      for i < n && !(err.has_value ()) {
        let tag: NamedType IrType = tags.get i;
        let rt: (Optional String, IrType) = rewrite_type_self_rec (tag.typ.get (), alias_id, params, self_var, pos);
        if rt.0.has_value () {
          err <- rt.0;
        } else {
          new_tags.push_back (struct { id = tag.id, typ = SharedPtr::make_shared [IrType] rt.1 });
        }
        i <- i + 1;
      }
      if err.has_value () { return (err, *typ); }
      let res: IrType = IrType::new_variant new_tags;
      (Optional::none [String] (), set res { pos = (*typ).pos })
    },
    _ => (Optional::none [String] (), *typ)
  }
}

fn rewrite_single_decl(d: &IrDecl) -> (Optional String, IrDecl) {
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
        return (Optional::none [String] (), *d);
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

      let r: (Optional String, IrType) = rewrite_type_self_rec (&cur, &(ad.id), &params, &self_var, &((*d).pos));
      if r.0.has_value () { return (r.0, *d); }

      let result: IrType = IrType::new_mu (self_var, IrKind::new_type (), r.1);
      let ri: i64 = pn - 1;
      for ri >= 0 {
        let p: ParamInfo = params.get ri;
        result <- IrType::new_lambda (p.name, p.kind, result);
        ri <- ri - 1;
      }
      let new_d: IrDecl = IrDecl::new_alias (ad.id, ad.kind, result, (*d).export_flag);
      (Optional::none [String] (), set new_d { pos = (*d).pos })
    },
    _ => (Optional::none [String] (), *d)
  }
}

pub fn rewrite_self_recursive_decls(decls: &Vector IrDecl) -> (Optional String, Vector IrDecl) {
  let out: Vector IrDecl = Vector::mk [IrDecl] ();
  let n: i64 = decls.size ();
  let i: i64 = 0;
  let err: Optional String = Optional::none [String] ();
  for i < n && !(err.has_value ()) {
    let d: IrDecl = decls.get i;
    let r: (Optional String, IrDecl) = rewrite_single_decl (&d);
    if r.0.has_value () {
      err <- r.0;
    } else {
      out.push_back r.1;
    }
    i <- i + 1;
  }
  (err, out)
}

pub fn rewrite_self_recursive_module(mod_in: &IrModule) -> (Optional String, IrModule) {
  let r_imp: (Optional String, Vector IrDecl) = rewrite_self_recursive_decls (&((*mod_in).import_decls));
  if r_imp.0.has_value () { return (r_imp.0, *mod_in); }

  let new_files: Vector IrFile = Vector::mk [IrFile] ();
  let fn_len: i64 = (*mod_in).files.size ();
  let fi: i64 = 0;
  let err: Optional String = Optional::none [String] ();
  for fi < fn_len && !(err.has_value ()) {
    let f: IrFile = (*mod_in).files.get fi;
    let rf: (Optional String, Vector IrDecl) = rewrite_self_recursive_decls (&(f.decls));
    if rf.0.has_value () {
      err <- rf.0;
    } else {
      new_files.push_back (set f { decls = rf.1 });
    }
    fi <- fi + 1;
  }
  if err.has_value () { return (err, *mod_in); }

  (Optional::none [String] (), set (*mod_in) {
    import_decls = r_imp.1,
    files = new_files
  })
}
