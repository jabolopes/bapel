implements bapel.compiler.normalize

imports {
  bapel.collections
  bapel.compiler.ast
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.region
}

fn is_builtin_type(name: String) -> bool {
  name == "bool" || name == "i8" || name == "i16" || name == "i32" ||
  name == "i64" || name == "u8" || name == "u16" || name == "u32" ||
  name == "u64" || name == "f32" || name == "f64" || name == "void" ||
  name == "Static" || name == "Global" || name == "RegionHandle" ||
  name == "RegionPtr" || name == "RegionMutPtr" || name == "Self"
}

fn is_builtin_term(name: String) -> bool {
  name == "true" || name == "false" || name == "||" || name == "&&" || name == "!"
}

fn is_unit_else_block(e: &AstExpr) -> bool {
  if e.data is ast_block exprs && exprs.size () == 1 {
    let e0 = exprs.get 0;
    if e0.data is ast_tuple elems && elems.size () == 0 {
      return true;
    }
  }
  false
}

fn scope_contains(scope_vec: &Vec String, name: String) -> bool {
  for s in *scope_vec {
    if s.eq (&name) {
      return true;
    }
  }
  false
}

fn pop_scope_to(scope_vec: &Vec String, target_len: i64) -> () {
  for scope_vec.size () > target_len {
    scope_vec.pop_back ();
  }
}

scope ['m: Region] {
  fn expr_has_is_bindings(e: &AstExpr 'm) -> bool {
    match e.data {
      ast_is is_e => is_e.pat.has_bindings (),
      ast_app_term at => {
        if !(at.fun.is_set ()) || !(at.arg.is_set ()) { return false; }
        let fun_e: AstExpr 'm = *(at.fun.as_raw ());
        let arg_e: AstExpr 'm = *(at.arg.as_raw ());
        if fun_e.data is ast_var v && v == "&&" && arg_e.data is ast_tuple elems && elems.size () == 2 {
          let lhs = elems.get 0;
          let rhs = elems.get 1;
          return expr_has_is_bindings &lhs || expr_has_is_bindings &rhs;
        }
        false
      },
      _ => false
    }
  }

  fn make_bool_match(
    reg: RegionHandle 'm,
    cond_ir: IrTerm 'm,
    then_ir: IrTerm 'm,
    else_ir: IrTerm 'm,
    pos: Pos 'm
  ) -> IrTerm 'm {
    let none_t = Optional.none [IrType 'm] ();
    let arms = Vec.mk reg;
    let true_arm = struct (MatchArm 'm (IrTerm 'm)) {
      tag = "true_t",
      arg = "_",
      body = reg.alloc then_ir,
      index = Optional.none (),
      by_ref = false
    };
    arms.push true_arm;
    let false_arm = struct (MatchArm 'm (IrTerm 'm)) {
      tag = "false_t",
      arg = "_",
      body = reg.alloc else_ir,
      index = Optional.none (),
      by_ref = false
    };
    arms.push false_arm;
    IrTerm.new_match (reg, cond_ir, arms, none_t, pos)
  }

  fn comp_lower_and_resolve(
    mod_reg: RegionHandle 'm,
    mod_in: &AstModule 'm
  ) -> Result (IrModule 'm) (String 'm) {
    let mod = *mod_in;
    region tmp : Global {
      let local_types = Map.mk tmp;
      let local_terms = Map.mk tmp;
      for f in mod.files {
        for d in f.decls {
          index_local_decl (tmp, &d, &local_types, &local_terms);
        }
        for fn_val in f.functions {
          local_terms.insert (fn_val.id.clone_into tmp, !(fn_val.export_flag));
        }
        for ti in f.trait_impls {
          if ti.case_val is inherent_impl {
            let base = ti.type_name.base_name ();
            if !(base.empty ()) {
              for m in ti.methods {
                let sb = StringBuilder.mk tmp;
                format (&sb, "{base}::{m.id}");
                local_terms.insert (sb.freeze (), false);
              }
            }
          }
        }
        for ti in f.synth_trait_impls {
          if ti.case_val is inherent_impl {
            let base = ti.type_name.base_name ();
            if !(base.empty ()) {
              for m in ti.methods {
                let sb = StringBuilder.mk tmp;
                format (&sb, "{base}::{m.id}");
                local_terms.insert (sb.freeze (), false);
              }
            }
          }
        }
      }

      let decls_by_mod: Map tmp (String tmp) (Vec tmp (IrDecl 'm)) = Map.mk tmp;
      for d in mod.import_decls {
        let k = d.module_id.clone_into tmp;
        match decls_by_mod.get &k {
          some v => {
            v.push d;
            decls_by_mod.insert (k, v);
          },
          none _ => {
            let v = Vec.mk tmp;
            v.push d;
            decls_by_mod.insert (k, v);
          }
        }
      }

      let out_decls = Vec.mk mod_reg;
      let out_trait_impls = Vec.mk mod_reg;
      let out_functions = Vec.mk mod_reg;
      for f in mod.files {
        let imp_types = Map.mk tmp;
        let imp_terms = Map.mk tmp;
        if mod.module_id.name != "bapel.core" {
          let core_name: String tmp = "bapel.core";
          if decls_by_mod.get &core_name is some md {
            for d in md {
              index_import_decl (tmp, &d, &imp_types, &imp_terms);
            }
          }
        }
        for imp in f.file_imports {
          let mname = imp.module_id.name.clone_into tmp;
          if decls_by_mod.get &mname is some md {
            for d in md {
              index_import_decl (tmp, &d, &imp_types, &imp_terms);
            }
          }
        }

        let env = struct ResolveEnv {
          mod_reg = mod_reg,
          reg = tmp,
          cur_mod_id = mod.module_id.name,
          local_types = local_types,
          local_terms = local_terms,
          imp_types = imp_types,
          imp_terms = imp_terms,
          tscope = Vec.mk tmp,
          vscope = Vec.mk tmp,
          pat_counter = 0,
          err = Optional.none ()
        };

        for d in f.decls {
          out_decls.push (resolve_decl (&env, d));
        }
        let file_tis = Vec.mk mod_reg;
        for ti in f.trait_impls {
          file_tis.push (lower_trait_impl (&env, &ti));
        }
        let cleaned_tis = clean_trait_impls (mod_reg, &file_tis);
        let raw_resolved_decls = Vec.mk mod_reg;
        for d in f.raw_decls {
          raw_resolved_decls.push (resolve_decl (&env, d));
        }
        let synth_tis = comp_synthesize_variant_constructors (mod_reg, &raw_resolved_decls, &cleaned_tis);
        for ti in synth_tis {
          out_trait_impls.push ti;
        }
        for fn_val in f.functions {
          out_functions.push (lower_function (&env, &fn_val));
        }
        if env.err is some e {
          return Result.err e;
        }
      }

      Result.ok (struct IrModule {
        module_id = mod.module_id,
        mod_imports = mod.mod_imports,
        mod_impls = mod.mod_impls,
        mod_flags = mod.mod_flags,
        import_decls = mod.import_decls,
        decls = out_decls,
        trait_impls = out_trait_impls,
        functions = out_functions
      })
    }
  }

  fn index_local_decl(
    reg: RegionHandle 'm,
    d: &IrDecl,
    local_types: &Map 'm (String 'm) bool,
    local_terms: &Map 'm (String 'm) bool
  ) -> () {
    let is_int = !(d.export_flag);
    match d.data {
      alias_decl ad => {
        local_types.insert (ad.id.clone_into reg, is_int);
      },
      name_decl nd => {
        local_types.insert (nd.id.clone_into reg, is_int);
      },
      term_decl td => {
        local_terms.insert (td.id.clone_into reg, is_int);
      },
      trait_decl td => {
        local_types.insert (td.id.clone_into reg, is_int);
        for m in td.methods {
          let sb = StringBuilder.mk reg;
          format (&sb, "{td.id}::{m.id}");
          local_terms.insert (sb.freeze (), is_int);
        }
      },
      impl_decl id => {
        if id.case_val is inherent_impl {
          let base = id.type_name.base_name ();
          if !(base.empty ()) {
            for m in id.methods {
              let sb = StringBuilder.mk reg;
              format (&sb, "{base}::{m.id}");
              local_terms.insert (sb.freeze (), false);
            }
          }
        }
      }
    }
  }
}

scope ['m: Region, 'r: Region] {
  type ResolveEnv = struct {
    mod_reg: RegionHandle 'm,
    reg: RegionHandle 'r,
    cur_mod_id: String 'm,
    local_types: Map 'r (String 'r) bool,
    local_terms: Map 'r (String 'r) bool,
    imp_types: Map 'r (String 'r) (String 'm),
    imp_terms: Map 'r (String 'r) (String 'm),
    tscope: Vec 'r (String 'm),
    vscope: Vec 'r (String 'm),
    pat_counter: i64,
    err: Optional (String 'm)
  }

  impl ResolveEnv 'm 'r {
    fn gen_id(self: &Self, pfx: String) -> String 'm {
      let idx = self.pat_counter;
      self.pat_counter <- idx + 1;
      let sb = StringBuilder.mk self.mod_reg;
      format (&sb, "${pfx}{idx}");
      sb.freeze ()
    }
  }

  fn set_resolve_err(env: &ResolveEnv 'm 'r, pos: Pos 'm, msg: String) -> () {
    if env.err is none {
      let sb = StringBuilder.mk env.mod_reg;
      format (&sb, "{pos}: {msg}");
      env.err <- Optional.some (sb.freeze ());
    }
  }

  fn collect_and_conjuncts(e: &AstExpr 'm, out: &Vec 'r (AstExpr 'm)) -> () {
    if e.data is ast_app_term at && at.fun.is_set () && at.arg.is_set () {
      let fun_e: AstExpr 'm = *(at.fun.as_raw ());
      let arg_e: AstExpr 'm = *(at.arg.as_raw ());
      if fun_e.data is ast_var v && v == "&&" && arg_e.data is ast_tuple elems && elems.size () == 2 {
        let lhs = elems.get 0;
        let rhs = elems.get 1;
        collect_and_conjuncts (&lhs, out);
        collect_and_conjuncts (&rhs, out);
        return ();
      }
    }
    out.push (*e);
  }

  fn lower_cond_list(
    env: &ResolveEnv 'm 'r,
    conjuncts: &Vec 'r (AstExpr 'm),
    idx: i64,
    then_ast: &AstExpr 'm,
    fallback: IrTerm 'm,
    pos: Pos 'm
  ) -> IrTerm 'm {
    let reg = env.mod_reg;
    let none_t = Optional.none [IrType 'm] ();
    if idx >= conjuncts.size () {
      return lower_expr (env, then_ast);
    }
    let c = conjuncts.get idx;
    match c.data {
      ast_is is_e => {
        let scrut = if is_e.expr.is_set () { lower_expr (env, is_e.expr.as_raw ()) } else { IrTerm.new_unit pos };
        let saved_v = env.vscope.size ();
        push_pattern_vscope (env, &is_e.pat);
        let raw_body = lower_cond_list (env, conjuncts, idx + 1, then_ast, fallback, pos);
        pop_scope_to (&env.vscope, saved_v);

        let arm_arg: String 'm = "";
        let arm_by_ref = false;
        let body = raw_body;
        match is_e.pat {
          pat_var v => {
            arm_arg <- v.name;
            arm_by_ref <- v.by_ref;
          },
          _ => {
            let tmp_name = next_pat_tmp env;
            arm_arg <- tmp_name;
            arm_by_ref <- true;
            body <- prepend_ir_pattern_bindings (env, &is_e.pat, tmp_name, raw_body, c.pos);
          }
        }

        let arms = Vec.mk reg;
        let match_arm = struct (MatchArm 'm (IrTerm 'm)) {
          tag = is_e.tag,
          arg = arm_arg,
          body = reg.alloc body,
          index = Optional.none (),
          by_ref = arm_by_ref
        };
        arms.push match_arm;
        let wild_arm = struct (MatchArm 'm (IrTerm 'm)) {
          tag = "_",
          arg = "",
          body = reg.alloc fallback,
          index = Optional.none (),
          by_ref = false
        };
        arms.push wild_arm;

        if is_pure_lvalue_ir &scrut {
          IrTerm.new_match (reg, scrut, arms, none_t, c.pos)
        } else {
          let scrut_name = next_pat_tmp env;
          let let_scrut = IrTerm.new_let (reg, scrut_name, none_t, scrut, none_t, c.pos);
          let scrut_var = IrTerm.new_var (scrut_name, pos);
          scrut_var.pos <- c.pos;
          let m_term = IrTerm.new_match (reg, scrut_var, arms, none_t, c.pos);
          let stmts = Vec.mk reg;
          stmts.push let_scrut;
          stmts.push m_term;
          IrTerm.new_block (stmts, none_t, c.pos)
        }
      },
      _ => {
        let cond_ir = lower_expr (env, &c);
        let rest_ir = lower_cond_list (env, conjuncts, idx + 1, then_ast, fallback, pos);
        let then_ir = if rest_ir.data is block {
          rest_ir
        } else {
          let bv = Vec.mk reg;
          bv.push rest_ir;
          IrTerm.new_block (bv, none_t, pos)
        };
        make_bool_match (reg, cond_ir, then_ir, fallback, pos)
      }
    }
  }

  fn lower_cond_chain(
    env: &ResolveEnv 'm 'r,
    cond: &AstExpr 'm,
    then_ast: &AstExpr 'm,
    fallback: IrTerm 'm,
    pos: Pos 'm
  ) -> IrTerm 'm {
    let conjuncts = Vec.mk env.reg;
    collect_and_conjuncts (cond, &conjuncts);
    lower_cond_list (env, &conjuncts, 0, then_ast, fallback, pos)
  }

  fn resolve_type_symbol(env: &ResolveEnv 'm 'r, sym: IrSymbol 'm) -> IrSymbol 'm {
    if !(sym.module_id.empty ()) {
      return sym;
    }
    if is_builtin_type sym.name || scope_contains (&env.tscope, sym.name) {
      return sym;
    }
    let key = sym.name.clone_into env.reg;
    if env.local_types.get &key is some is_int {
      return IrSymbol.resolved (env.cur_mod_id, sym.name, is_int);
    }
    if env.imp_types.get &key is some imp_mod {
      return IrSymbol.resolved (imp_mod, sym.name, false);
    }
    IrSymbol.resolved ("__unresolved", sym.name, false)
  }

  fn is_term_in_scope(env: &ResolveEnv 'm 'r, name: String) -> bool {
    if is_builtin_term name || scope_contains (&env.vscope, name) {
      return true;
    }
    let key = name.clone_into env.reg;
    env.local_terms.contains &key || env.imp_terms.contains &key
  }

  fn resolve_term_symbol(env: &ResolveEnv 'm 'r, sym: IrSymbol 'm) -> IrSymbol 'm {
    if !(sym.module_id.empty ()) {
      return sym;
    }
    if is_builtin_term sym.name || scope_contains (&env.vscope, sym.name) {
      return sym;
    }
    let key = sym.name.clone_into env.reg;
    if env.local_terms.get &key is some is_int {
      return IrSymbol.resolved (env.cur_mod_id, sym.name, is_int);
    }
    if env.imp_terms.get &key is some imp_mod {
      return IrSymbol.resolved (imp_mod, sym.name, false);
    }
    IrSymbol.resolved ("__unresolved", sym.name, false)
  }

  fn resolve_type_param(
    env: &ResolveEnv 'm 'r,
    tp: TypeParam 'm (IrType 'm)
  ) -> TypeParam 'm (IrType 'm) {
    let nb = tp.bounds.size ();
    if nb == 0 {
      return tp;
    }
    let new_bounds = Vec.mk env.mod_reg;
    for b in tp.bounds {
      new_bounds.push (resolve_type (env, b));
    }
    struct TypeParam {
      var = tp.var,
      kind = tp.kind,
      bounds = new_bounds
    }
  }

  fn resolve_type(env: &ResolveEnv 'm 'r, typ: IrType 'm) -> IrType 'm {
    let pos = typ.pos;
    match typ.data {
      name_t sym => {
        let rsym = resolve_type_symbol (env, sym);
        IrType.mk (variant { (IrTypeData 'm (IrType 'm)) name_t = rsym }, pos)
      },
      app_t a => {
        let rf = resolve_type (env, a.fun.get ());
        let ra = resolve_type (env, a.arg.get ());
        let out = IrType.new_app (env.mod_reg, rf, ra);
        IrType.mk (out.data, pos)
      },
      array_t a => {
        let re = resolve_type (env, a.elem.get ());
        let out = IrType.new_array (env.mod_reg, re, a.size);
        IrType.mk (out.data, pos)
      },
      fun_t f => {
        let ra = resolve_type (env, f.arg.get ());
        let rr = resolve_type (env, f.ret.get ());
        let out = IrType.new_fun (env.mod_reg, ra, rr);
        IrType.mk (out.data, pos)
      },
      forall_t f => {
        let rtp = resolve_type_param (env, f.param);
        let saved = env.tscope.size ();
        env.tscope.push rtp.var;
        let rb = resolve_type (env, f.body.get ());
        pop_scope_to (&env.tscope, saved);
        let out = IrType.new_forall (env.mod_reg, rtp, rb);
        IrType.mk (out.data, pos)
      },
      lambda_t l => {
        let saved = env.tscope.size ();
        env.tscope.push l.var;
        let rb = resolve_type (env, l.body.get ());
        pop_scope_to (&env.tscope, saved);
        let out = IrType.new_lambda (env.mod_reg, l.var, l.kind, rb);
        IrType.mk (out.data, pos)
      },
      mu_t m => {
        let saved = env.tscope.size ();
        env.tscope.push m.var;
        let rb = resolve_type (env, m.body.get ());
        pop_scope_to (&env.tscope, saved);
        let out = IrType.new_mu (env.mod_reg, m.var, m.kind, rb);
        IrType.mk (out.data, pos)
      },
      struct_t fields => {
        let new_fields = Vec.mk env.mod_reg;
        for f in fields {
          let rt = resolve_type (env, f.typ.get ());
          new_fields.push (struct NamedType { id = f.id, typ = env.mod_reg.alloc rt });
        }
        IrType.mk (variant { (IrTypeData 'm (IrType 'm)) struct_t = new_fields }, pos)
      },
      tuple_t elems => {
        let new_elems = Vec.mk env.mod_reg;
        for e in elems {
          new_elems.push (resolve_type (env, e));
        }
        IrType.mk (variant { (IrTypeData 'm (IrType 'm)) tuple_t = new_elems }, pos)
      },
      variant_t tags => {
        let new_tags = Vec.mk env.mod_reg;
        for t in tags {
          let rt = resolve_type (env, t.typ.get ());
          new_tags.push (struct NamedType { id = t.id, typ = env.mod_reg.alloc rt });
        }
        IrType.mk (variant { (IrTypeData 'm (IrType 'm)) variant_t = new_tags }, pos)
      },
      _ => typ
    }
  }

  fn resolve_signature(
    env: &ResolveEnv 'm 'r,
    sig: IrSignature 'm
  ) -> IrSignature 'm {
    let saved_t = env.tscope.size ();
    let new_tps = Vec.mk env.mod_reg;
    for tp_in in sig.type_params {
      let tp = resolve_type_param (env, tp_in);
      env.tscope.push tp.var;
      new_tps.push tp;
    }
    let new_args = Vec.mk env.mod_reg;
    for a in sig.args {
      new_args.push (struct FunctionArg { id = a.id, typ = resolve_type (env, a.typ) });
    }
    let rret = resolve_type (env, sig.ret_type);
    pop_scope_to (&env.tscope, saved_t);
    struct IrSignature {
      id = sig.id,
      type_params = new_tps,
      args = new_args,
      ret_type = rret
    }
  }

  fn resolve_decl(env: &ResolveEnv 'm 'r, d: IrDecl 'm) -> IrDecl 'm {
    match d.data {
      term_decl td => {
        let rt = resolve_type (env, td.typ);
        let out = IrDecl.new_term (td.id, rt, d.export_flag, d.pos);
        struct IrDecl { data = out.data, module_id = d.module_id, export_flag = d.export_flag, is_extern = d.is_extern, pos = d.pos }
      },
      alias_decl ad => {
        let rt = resolve_type (env, ad.typ);
        let out = IrDecl.new_alias (ad.id, ad.kind, rt, d.export_flag);
        struct IrDecl { data = out.data, module_id = d.module_id, export_flag = d.export_flag, is_extern = d.is_extern, pos = d.pos }
      },
      trait_decl td => {
        let saved_t = env.tscope.size ();
        let new_tps = Vec.mk env.mod_reg;
        for tp_in in td.type_params {
          let tp = resolve_type_param (env, tp_in);
          env.tscope.push tp.var;
          new_tps.push tp;
        }
        let new_methods = Vec.mk env.mod_reg;
        for m in td.methods {
          new_methods.push (resolve_signature (env, m));
        }
        pop_scope_to (&env.tscope, saved_t);
        let out = IrDecl.new_trait (td.id, new_tps, new_methods, d.export_flag, d.pos);
        struct IrDecl { data = out.data, module_id = d.module_id, export_flag = d.export_flag, is_extern = d.is_extern, pos = d.pos }
      },
      impl_decl id => {
        let saved_t = env.tscope.size ();
        let new_tps = Vec.mk env.mod_reg;
        for tp_in in id.type_params {
          let tp = resolve_type_param (env, tp_in);
          env.tscope.push tp.var;
          new_tps.push tp;
        }
        let rtt = resolve_type (env, id.trait_type);
        let rtn = resolve_type (env, id.type_name);
        let new_methods = Vec.mk env.mod_reg;
        for m in id.methods {
          new_methods.push (resolve_signature (env, m));
        }
        pop_scope_to (&env.tscope, saved_t);
        let out = IrDecl.new_impl (id.case_val, new_tps, rtt, rtn, new_methods, d.pos);
        struct IrDecl { data = out.data, module_id = d.module_id, export_flag = d.export_flag, is_extern = d.is_extern, pos = d.pos }
      },
      _ => d
    }
  }

  fn index_import_decl(
    reg: RegionHandle 'r,
    d: &IrDecl 'm,
    imp_types: &Map 'r (String 'r) (String 'm),
    imp_terms: &Map 'r (String 'r) (String 'm)
  ) -> () {
    let mid = d.module_id;
    match d.data {
      alias_decl ad => {
        imp_types.insert (ad.id.clone_into reg, mid);
      },
      name_decl nd => {
        imp_types.insert (nd.id.clone_into reg, mid);
      },
      term_decl td => {
        imp_terms.insert (td.id.clone_into reg, mid);
      },
      trait_decl td => {
        imp_types.insert (td.id.clone_into reg, mid);
        for m in td.methods {
          let sb = StringBuilder.mk reg;
          format (&sb, "{td.id}::{m.id}");
          imp_terms.insert (sb.freeze (), mid);
        }
      },
      impl_decl id => {
        if id.case_val is inherent_impl {
          let base = id.type_name.base_name ();
          if !(base.empty ()) {
            for m in id.methods {
              let sb = StringBuilder.mk reg;
              format (&sb, "{base}::{m.id}");
              imp_terms.insert (sb.freeze (), mid);
            }
          }
        }
      }
    }
  }

  fn lower_expr(
    env: &ResolveEnv 'm 'r,
    expr: &AstExpr 'm
  ) -> IrTerm 'm {
    let reg = env.mod_reg;
    let none_t = Optional.none [IrType 'm] ();
    let pos = expr.pos;
    match expr.data {
      ast_app_term at => {
        if at.fun.is_set () && at.arg.is_set () {
          let fun_e: AstExpr 'm = *(at.fun.as_raw ());
          let arg_e: AstExpr 'm = *(at.arg.as_raw ());
          if arg_e.data is ast_tuple elems && elems.size () == 2 {
            let op_name: String 'm = "";
            let op_targ = Optional.none [IrType 'm] ();
            match fun_e.data {
              ast_var v => { op_name <- v; },
              ast_app_type fun_at => {
                if fun_at.fun.is_set () {
                  let inner_f: AstExpr 'm = *(fun_at.fun.as_raw ());
                  if inner_f.data is ast_var v {
                    op_name <- v;
                    op_targ <- Optional.some (resolve_type (env, fun_at.arg));
                  }
                }
              },
              _ => ()
            }
            let arith_fn: String 'm = if op_name == "+" { "Numeric::add" }
              else if op_name == "-" { "Numeric::sub" }
              else if op_name == "*" { "Numeric::mul" }
              else if op_name == "/" { "Numeric::div" }
              else if op_name == "%" { "Integer::rem" }
              else { "" };
            if !(arith_fn.empty ()) {
              let lhs_ast = elems.get 0;
              let rhs_ast = elems.get 1;
              let lhs_ir = lower_expr (env, &lhs_ast);
              let rhs_ir = lower_expr (env, &rhs_ast);
              let args = Vec.mk reg;
              args.push lhs_ir;
              args.push rhs_ir;
              let fn_ir = IrTerm.new_var (arith_fn, pos);
              if op_targ is some ta {
                fn_ir <- IrTerm.new_app_type (reg, fn_ir, ta, none_t, fun_e.pos);
              }
              return IrTerm.new_app_term (reg, fn_ir, IrTerm.new_tuple (args, pos), none_t, pos);
            }
            let cmp_fn: String 'm = if op_name == "==" { "eq_op" }
              else if op_name == "!=" { "neq_op" }
              else if op_name == "<" { "lt_op" }
              else if op_name == "<=" { "le_op" }
              else if op_name == ">" { "gt_op" }
              else if op_name == ">=" { "ge_op" }
              else { "" };
            if !(cmp_fn.empty ()) {
              let lhs_ast = elems.get 0;
              let rhs_ast = elems.get 1;
              let lhs_ir = lower_expr (env, &lhs_ast);
              let rhs_ir = lower_expr (env, &rhs_ast);
              let ptr_mk_l: IrTerm 'm = IrTerm.new_var ("Ptr::mk", pos);
              let ptr_mk_r: IrTerm 'm = IrTerm.new_var ("Ptr::mk", pos);
              let args = Vec.mk reg;
              args.push (IrTerm.new_app_term (reg, ptr_mk_l, lhs_ir, none_t, lhs_ast.pos));
              args.push (IrTerm.new_app_term (reg, ptr_mk_r, rhs_ir, none_t, rhs_ast.pos));
              let fn_ir = IrTerm.new_var (cmp_fn, pos);
              if op_targ is some ta {
                fn_ir <- IrTerm.new_app_type (reg, fn_ir, ta, none_t, fun_e.pos);
              }
              return IrTerm.new_app_term (reg, fn_ir, IrTerm.new_tuple (args, pos), none_t, pos);
            }
          }
          if fun_e.data is ast_var v && v == "ifelse" && arg_e.data is ast_tuple elems && elems.size () == 3 {
            let cond_ast = elems.get 0;
            let then_ast = elems.get 1;
            let else_ast = elems.get 2;
            if expr_has_is_bindings &cond_ast {
              if !(is_unit_else_block &else_ast) {
                set_resolve_err (env, pos, "'is' pattern bindings are not allowed in 'if ... else ...'; use 'match' instead");
                return IrTerm.new_unit pos;
              }
              return lower_cond_chain (env, &cond_ast, &then_ast, IrTerm.new_unit pos, pos);
            }
            let cond_ir = lower_expr (env, &cond_ast);
            let then_ir = lower_expr (env, &then_ast);
            let else_ir = lower_expr (env, &else_ast);
            return make_bool_match (reg, cond_ir, then_ir, else_ir, pos);
          }
        }
        let fun = if at.fun.is_set () { lower_expr (env, at.fun.as_raw ()) } else { IrTerm.new_unit pos };
        let arg = if at.arg.is_set () { lower_expr (env, at.arg.as_raw ()) } else { IrTerm.new_unit pos };
        IrTerm.new_app_term (reg, fun, arg, none_t, pos)
      },
      ast_app_type at => {
        let fun = if at.fun.is_set () { lower_expr (env, at.fun.as_raw ()) } else { IrTerm.new_unit pos };
        let arg_t = resolve_type (env, at.arg);
        IrTerm.new_app_type (reg, fun, arg_t, none_t, pos)
      },
      ast_assign a => {
        let ret = if a.ret.is_set () { lower_expr (env, a.ret.as_raw ()) } else { IrTerm.new_unit pos };
        let arg = if a.arg.is_set () { lower_expr (env, a.arg.as_raw ()) } else { IrTerm.new_unit pos };
        IrTerm.new_assign (reg, arg, ret, none_t, pos)
      },
      ast_block exprs => {
        let saved_v = env.vscope.size ();
        let terms = Vec.mk reg;
        for e in exprs {
          match e.data {
            ast_let lt => {
              let vt = match lt.var_type {
                some t => Optional.some (resolve_type (env, t)),
                none _ => Optional.none ()
              };
              let val = if lt.value.is_set () { lower_expr (env, lt.value.as_raw ()) } else { IrTerm.new_unit pos };
              emit_ir_pattern_bindings (env, &lt.pat, vt, val, e.pos, &terms);
              push_pattern_vscope (env, &lt.pat);
            },
            _ => {
              terms.push (lower_expr (env, &e));
            }
          }
        }
        pop_scope_to (&env.vscope, saved_v);
        IrTerm.new_block (terms, none_t, pos)
      },
      ast_const lit => {
        let t = IrTerm.new_const (lit, pos);
        t.pos <- pos;
        t
      },
      ast_for_in f => {
        let iter_expr = if f.iter.is_set () { lower_expr (env, f.iter.as_raw ()) } else { IrTerm.new_unit pos };
        let saved_v = env.vscope.size ();
        push_pattern_vscope (env, &f.pat);
        let raw_body = if f.body.is_set () { lower_expr (env, f.body.as_raw ()) } else { IrTerm.new_unit pos };
        pop_scope_to (&env.vscope, saved_v);

        let loop_var: String 'm = "";
        let is_by_ref = false;
        let body = raw_body;
        match f.pat {
          pat_var v => {
            loop_var <- v.name;
            is_by_ref <- v.by_ref;
          },
          _ => {
            let tmp_name = next_pat_tmp env;
            loop_var <- tmp_name;
            body <- prepend_ir_pattern_bindings (env, &f.pat, tmp_name, raw_body, pos);
          }
        }

        let iter_method: String 'm = if is_by_ref { "iter_ptr" } else { "iter" };
        let iter_proj = IrTerm.new_projection (reg, iter_expr, iter_method, none_t, none_t, pos);
        let iter_call = IrTerm.new_app_term (reg, iter_proj, IrTerm.new_unit pos, none_t, pos);
        let it_name = env.gen_id "it";
        let let_it = IrTerm.new_let (reg, it_name, none_t, iter_call, none_t, pos);

        let it_var = IrTerm.new_var (it_name, pos);
        it_var.pos <- pos;
        let next_proj = IrTerm.new_projection (reg, it_var, "next", none_t, none_t, pos);
        let next_call = IrTerm.new_app_term (reg, next_proj, IrTerm.new_unit pos, none_t, pos);

        let arms = Vec.mk reg;
        let none_body = IrTerm.new_break (none_t, pos);
        let none_arm = struct (MatchArm 'm (IrTerm 'm)) {
          tag = "none",
          arg = "_",
          body = reg.alloc none_body,
          index = Optional.none (),
          by_ref = false
        };
        arms.push none_arm;
        let some_arm = struct (MatchArm 'm (IrTerm 'm)) {
          tag = "some",
          arg = loop_var,
          body = reg.alloc body,
          index = Optional.none (),
          by_ref = false
        };
        arms.push some_arm;
        let next_name = env.gen_id "next";
        let let_next = IrTerm.new_let (reg, next_name, none_t, next_call, none_t, pos);
        let next_var = IrTerm.new_var (next_name, pos);
        next_var.pos <- pos;
        let match_term = IrTerm.new_match (reg, next_var, arms, none_t, pos);

        let loop_v = Vec.mk reg;
        loop_v.push let_next;
        loop_v.push match_term;
        let loop_block = IrTerm.new_block (loop_v, none_t, pos);
        let loop_term = IrTerm.new_loop (reg, loop_block, none_t, pos);

        let outer_v = Vec.mk reg;
        outer_v.push let_it;
        outer_v.push loop_term;
        IrTerm.new_block (outer_v, none_t, pos)
      },
      ast_fmt f => {
        let writer_ir = if f.writer.is_set () { lower_expr (env, f.writer.as_raw ()) } else { IrTerm.new_unit pos };
        let w_name = env.gen_id "w";
        let let_w = IrTerm.new_let (reg, w_name, none_t, writer_ir, none_t, pos);

        let stmts = Vec.mk reg;
        stmts.push let_w;

        for part in f.parts {
          match part {
            fmt_lit s => {
              let w_var = IrTerm.new_var (w_name, pos);
              w_var.pos <- pos;
              let ws_proj = IrTerm.new_projection (reg, w_var, "write_str", none_t, none_t, pos);
              let lit_term = IrTerm.new_const (variant { (IrLiteral 'm) str_lit = s }, pos);
              lit_term.pos <- pos;
              let call = IrTerm.new_app_term (reg, ws_proj, lit_term, none_t, pos);
              stmts.push call;
            },
            fmt_expr fe => {
              let val_ir = if fe.expr.is_set () { lower_expr (env, fe.expr.as_raw ()) } else { IrTerm.new_unit pos };
              let v_name = env.gen_id "v";
              let let_v = IrTerm.new_let (reg, v_name, none_t, val_ir, none_t, pos);
              let v_var = IrTerm.new_var (v_name, pos);
              v_var.pos <- pos;
              let fmt_proj = IrTerm.new_projection (reg, v_var, "format", none_t, none_t, pos);
              let w_var = IrTerm.new_var (w_name, pos);
              w_var.pos <- pos;
              let spec_term = IrTerm.new_const (variant { (IrLiteral 'm) str_lit = fe.spec }, pos);
              spec_term.pos <- pos;
              let fmt_args = Vec.mk reg;
              fmt_args.push w_var;
              fmt_args.push spec_term;
              let fmt_tuple = IrTerm.new_tuple (fmt_args, pos);
              fmt_tuple.pos <- pos;
              let fmt_call = IrTerm.new_app_term (reg, fmt_proj, fmt_tuple, none_t, pos);
              let inner = Vec.mk reg;
              inner.push let_v;
              inner.push fmt_call;
              inner.push (IrTerm.new_unit pos);
              stmts.push (IrTerm.new_block (inner, none_t, pos));
            }
          }
        }

        stmts.push (IrTerm.new_unit pos);
        IrTerm.new_block (stmts, none_t, pos)
      },
      ast_for f => {
        if f.cond.is_set () {
          let brk_v = Vec.mk reg;
          brk_v.push (IrTerm.new_break (none_t, pos));
          let break_block = IrTerm.new_block (brk_v, none_t, pos);
          if expr_has_is_bindings (f.cond.as_raw ()) {
            let body_ast = if f.body.is_set () { *(f.body.as_raw ()) } else { AstExpr.new_tuple (Vec.mk reg, pos) };
            let cond_term = lower_cond_chain (env, f.cond.as_raw (), &body_ast, break_block, pos);
            let loop_v = Vec.mk reg;
            loop_v.push cond_term;
            let loop_body = IrTerm.new_block (loop_v, none_t, pos);
            return IrTerm.new_loop (reg, loop_body, none_t, pos);
          }
          let body = if f.body.is_set () { lower_expr (env, f.body.as_raw ()) } else { IrTerm.new_unit pos };
          let cond = lower_expr (env, f.cond.as_raw ());
          let match_term = make_bool_match (reg, cond, body, break_block, pos);
          let loop_v = Vec.mk reg;
          loop_v.push match_term;
          let loop_body = IrTerm.new_block (loop_v, none_t, pos);
          IrTerm.new_loop (reg, loop_body, none_t, pos)
        } else {
          let body = if f.body.is_set () { lower_expr (env, f.body.as_raw ()) } else { IrTerm.new_unit pos };
          IrTerm.new_loop (reg, body, none_t, pos)
        }
      },
      ast_break _ => IrTerm.new_break (none_t, pos),
      ast_continue _ => IrTerm.new_continue (none_t, pos),
      ast_try t => {
        let inner = if t.is_set () { lower_expr (env, t.as_raw ()) } else { IrTerm.new_unit pos };
        let ok_name = env.gen_id "tryv";
        let err_name = env.gen_id "trye";
        let ok_body = IrTerm.new_var (ok_name, pos);
        ok_body.pos <- pos;
        let err_var = IrTerm.new_var (err_name, pos);
        err_var.pos <- pos;
        let err_ctor_name: String 'm = "Result::err";
        let err_ctor = IrTerm.mk (
          variant { (IrTermData 'm (IrTerm 'm)) var_t = resolve_term_symbol (env, IrSymbol.mk err_ctor_name) },
          none_t,
          pos
        );
        let err_call = IrTerm.new_app_term (reg, err_ctor, err_var, none_t, pos);
        let err_ret = IrTerm.new_return (reg, err_call, none_t, pos);
        let arms: Vec 'm (MatchArm 'm (IrTerm 'm)) = Vec.mk reg;
        arms.push (struct (MatchArm 'm (IrTerm 'm)) {
          tag = "ok",
          arg = ok_name,
          body = reg.alloc ok_body,
          index = Optional.none (),
          by_ref = false
        });
        arms.push (struct (MatchArm 'm (IrTerm 'm)) {
          tag = "err",
          arg = err_name,
          body = reg.alloc err_ret,
          index = Optional.none (),
          by_ref = false
        });
        if is_pure_lvalue_ir &inner {
          IrTerm.new_match (reg, inner, arms, none_t, pos)
        } else {
          let scrut_name = next_pat_tmp env;
          let let_scrut = IrTerm.new_let (reg, scrut_name, none_t, inner, none_t, pos);
          let scrut_var = IrTerm.new_var (scrut_name, pos);
          scrut_var.pos <- pos;
          let m_term = IrTerm.new_match (reg, scrut_var, arms, none_t, pos);
          let stmts = Vec.mk reg;
          stmts.push let_scrut;
          stmts.push m_term;
          IrTerm.new_block (stmts, none_t, pos)
        }
      },
      ast_region r => {
        let saved_v = env.vscope.size ();
        let saved_t = env.tscope.size ();
        env.vscope.push r.name;
        env.tscope.push r.name;
        let body = if r.body.is_set () { lower_expr (env, r.body.as_raw ()) } else { IrTerm.new_unit pos };
        pop_scope_to (&env.vscope, saved_v);
        pop_scope_to (&env.tscope, saved_t);
        IrTerm.new_region (reg, r.name, r.parent, body, none_t, pos)
      },
      ast_injection inj => {
        let vt = resolve_type (env, inj.variant_type);
        let val = if inj.value.is_set () { lower_expr (env, inj.value.as_raw ()) } else { IrTerm.new_unit pos };
        IrTerm.new_injection (reg, vt, inj.tag, val, inj.tag_index, none_t, pos)
      },
      ast_lambda lam => {
        let arg_type = match lam.arg_type {
          some t => Optional.some (resolve_type (env, t)),
          none _ => Optional.none ()
        };
        let saved_v = env.vscope.size ();
        env.vscope.push lam.arg_id;
        let body = if lam.body.is_set () { lower_expr (env, lam.body.as_raw ()) } else { IrTerm.new_unit pos };
        pop_scope_to (&env.vscope, saved_v);
        IrTerm.new_lambda (reg, lam.arg_id, arg_type, body, false, lam.captures, lam.is_curried_arg, none_t, pos)
      },
      ast_let lt => {
        let vt = match lt.var_type {
          some t => Optional.some (resolve_type (env, t)),
          none _ => Optional.none ()
        };
        let val = if lt.value.is_set () { lower_expr (env, lt.value.as_raw ()) } else { IrTerm.new_unit pos };
        let stmts = Vec.mk reg;
        emit_ir_pattern_bindings (env, &lt.pat, vt, val, pos, &stmts);
        if stmts.size () == 1 {
          stmts.get 0
        } else {
          IrTerm.new_block (stmts, none_t, pos)
        }
      },
      ast_is is_e => {
        if is_e.pat.has_bindings () {
          set_resolve_err (env, pos, "'is' pattern bindings are only allowed in 'if' and 'for' conditions");
          return IrTerm.new_unit pos;
        }
        let scrut = if is_e.expr.is_set () { lower_expr (env, is_e.expr.as_raw ()) } else { IrTerm.new_unit pos };
        let true_t: IrTerm 'm = IrTerm.new_var ("true", pos);
        true_t.pos <- pos;
        let false_t: IrTerm 'm = IrTerm.new_var ("false", pos);
        false_t.pos <- pos;
        let arms = Vec.mk reg;
        let match_arm = struct (MatchArm 'm (IrTerm 'm)) {
          tag = is_e.tag,
          arg = "_",
          body = reg.alloc true_t,
          index = Optional.none (),
          by_ref = false
        };
        arms.push match_arm;
        let wild_arm = struct (MatchArm 'm (IrTerm 'm)) {
          tag = "_",
          arg = "",
          body = reg.alloc false_t,
          index = Optional.none (),
          by_ref = false
        };
        arms.push wild_arm;
        if is_pure_lvalue_ir &scrut {
          IrTerm.new_match (reg, scrut, arms, none_t, pos)
        } else {
          let scrut_name = next_pat_tmp env;
          let let_scrut = IrTerm.new_let (reg, scrut_name, none_t, scrut, none_t, pos);
          let scrut_var = IrTerm.new_var (scrut_name, pos);
          scrut_var.pos <- pos;
          let m_term = IrTerm.new_match (reg, scrut_var, arms, none_t, pos);
          let stmts = Vec.mk reg;
          stmts.push let_scrut;
          stmts.push m_term;
          IrTerm.new_block (stmts, none_t, pos)
        }
      },
      ast_cond_match arms => {
        let n = arms.size ();
        if n == 0 {
          set_resolve_err (env, pos, "empty match expression");
          return IrTerm.new_unit pos;
        }
        for i in Range.mk (0, n - 1) {
          let a = arms.get i;
          if a.cond.is_set () {
            let ce: AstExpr 'm = *(a.cond.as_raw ());
            if ce.data is ast_var v && v == "_" {
              set_resolve_err (env, ce.pos, "unreachable match arm after wildcard '_'");
              return IrTerm.new_unit pos;
            }
          }
        }
        let last_arm = arms.get (n - 1);
        let last_is_wild: bool = if last_arm.cond.is_set () {
          let ce: AstExpr 'm = *(last_arm.cond.as_raw ());
          match ce.data {
            ast_var v => v == "_",
            _ => false
          }
        } else {
          false
        };
        let acc = if last_is_wild {
          if last_arm.body.is_set () { lower_expr (env, last_arm.body.as_raw ()) } else { IrTerm.new_unit pos }
        } else {
          IrTerm.new_unit pos
        };
        let i = if last_is_wild { n - 2 } else { n - 1 };
        for i >= 0 {
          let a = arms.get i;
          let cond_ast = if a.cond.is_set () { *(a.cond.as_raw ()) } else { AstExpr.new_tuple (Vec.mk reg, pos) };
          let body_ast = if a.body.is_set () { *(a.body.as_raw ()) } else { AstExpr.new_tuple (Vec.mk reg, pos) };
          let conjuncts = Vec.mk env.reg;
          collect_and_conjuncts (&cond_ast, &conjuncts);
          if conjuncts.size () > 1 {
            let fb_name = env.gen_id "fb";
            let dummy_arg = struct (FunctionArg 'm) { id = "_", typ = IrType.new_name "i64" };
            let fb_body = if acc.data is block {
              acc
            } else {
              let bv = Vec.mk reg;
              bv.push acc;
              IrTerm.new_block (bv, none_t, pos)
            };
            let fb_lam = IrTerm.new_lambda (reg, dummy_arg.id, Optional.some dummy_arg.typ, fb_body, true, Vec.mk reg, false, none_t, pos);
            let let_fb = IrTerm.new_let (reg, fb_name, none_t, fb_lam, none_t, pos);
            let fb_var: IrTerm 'm = IrTerm.new_var (fb_name, pos);
            fb_var.pos <- pos;
            let zero_t: IrTerm 'm = IrTerm.new_const (variant { (IrLiteral 'm) int_lit = 0 }, pos);
            zero_t.pos <- pos;
            let fb_call = IrTerm.new_app_term (reg, fb_var, zero_t, none_t, pos);
            let arm_term = lower_cond_list (env, &conjuncts, 0, &body_ast, fb_call, cond_ast.pos);
            let stmts = Vec.mk reg;
            stmts.push let_fb;
            stmts.push arm_term;
            acc <- IrTerm.new_block (stmts, none_t, pos);
          } else {
            acc <- lower_cond_list (env, &conjuncts, 0, &body_ast, acc, cond_ast.pos);
          }
          i <- i - 1;
        }
        acc
      },
      ast_match m => {
        let term = if m.expr.is_set () { lower_expr (env, m.expr.as_raw ()) } else { IrTerm.new_unit pos };
        let arms = Vec.mk reg;
        for a in m.arms {
          let saved_v = env.vscope.size ();
          push_pattern_vscope (env, &a.pat);
          let raw_b = if a.body.is_set () { lower_expr (env, a.body.as_raw ()) } else { IrTerm.new_unit pos };
          pop_scope_to (&env.vscope, saved_v);
          let arm_arg: String 'm = "";
          let arm_by_ref = false;
          let b = raw_b;
          match a.pat {
            pat_var v => {
              arm_arg <- v.name;
              arm_by_ref <- v.by_ref;
            },
            _ => {
              let tmp_name = next_pat_tmp env;
              arm_arg <- tmp_name;
              arm_by_ref <- true;
              b <- prepend_ir_pattern_bindings (env, &a.pat, tmp_name, raw_b, pos);
            }
          }
          let ma = struct (MatchArm 'm (IrTerm 'm)) {
            tag = a.tag,
            arg = arm_arg,
            body = reg.alloc b,
            index = a.index,
            by_ref = arm_by_ref
          };
          arms.push ma;
        }
        if is_pure_lvalue_ir &term {
          IrTerm.new_match (reg, term, arms, none_t, pos)
        } else {
          let scrut_name = next_pat_tmp env;
          let let_scrut = IrTerm.new_let (reg, scrut_name, none_t, term, none_t, pos);
          let scrut_var = IrTerm.new_var (scrut_name, pos);
          scrut_var.pos <- pos;
          let m_term = IrTerm.new_match (reg, scrut_var, arms, none_t, pos);
          let stmts = Vec.mk reg;
          stmts.push let_scrut;
          stmts.push m_term;
          IrTerm.new_block (stmts, none_t, pos)
        }
      },
      ast_projection p => {
        if p.expr.is_set () {
          let base_expr = p.expr.as_raw ();
          if base_expr.data is ast_var base_name && !(is_term_in_scope (env, base_name)) {
            let sb = StringBuilder.mk reg;
            format (&sb, "{base_name}::{p.label}");
            let qual = sb.freeze ();
            let sym = resolve_term_symbol (env, IrSymbol.mk qual);
            if sym.module_id != "__unresolved" {
              return struct IrTerm {
                data = variant { (IrTermData 'm (IrTerm 'm)) var_t = sym },
                typ = none_t,
                pos = pos
              };
            }
          }
        }
        let term = if p.expr.is_set () { lower_expr (env, p.expr.as_raw ()) } else { IrTerm.new_unit pos };
        IrTerm.new_projection (reg, term, p.label, none_t, none_t, pos)
      },
      ast_return r => {
        let val = if r.is_set () { lower_expr (env, r.as_raw ()) } else { IrTerm.new_unit pos };
        IrTerm.new_return (reg, val, none_t, pos)
      },
      ast_struct s => {
        let tn = match s.type_name {
          some t => Optional.some (resolve_type (env, t)),
          none _ => Optional.none ()
        };
        let out = Vec.mk reg;
        for lv in s.values {
          let v = if lv.value.is_set () { lower_expr (env, lv.value.as_raw ()) } else { IrTerm.new_unit pos };
          let ilv = struct LabelValue { label = lv.label, value = reg.alloc v };
          out.push ilv;
        }
        IrTerm.new_named_struct (tn, out, none_t, pos)
      },
      ast_tuple elems => {
        let n = elems.size ();
        if n == 1 {
          let e0: AstExpr 'm = elems.get 0;
          let t = lower_expr (env, &e0);
          t.pos <- pos;
          t
        } else {
          let out = Vec.mk reg;
          for e in elems {
            out.push (lower_expr (env, &e));
          }
          let t = IrTerm.new_tuple (out, pos);
          t.pos <- pos;
          t
        }
      },
      ast_type_abs ta => {
        let saved_t = env.tscope.size ();
        env.tscope.push ta.param.var;
        let new_param = resolve_type_param (env, ta.param);
        let body = if ta.body.is_set () { lower_expr (env, ta.body.as_raw ()) } else { IrTerm.new_unit pos };
        pop_scope_to (&env.tscope, saved_t);
        IrTerm.new_type_abs (reg, new_param, body, none_t, pos)
      },
      ast_var v => {
        let sym = resolve_term_symbol (env, IrSymbol.mk v);
        struct IrTerm {
          data = variant { (IrTermData 'm (IrTerm 'm)) var_t = sym },
          typ = none_t,
          pos = pos
        }
      }
    }
  }

  fn lower_function(
    env: &ResolveEnv 'm 'r,
    f: &AstFunction 'm
  ) -> IrFunction 'm {
    env.pat_counter <- 0;
    let saved_t = env.tscope.size ();
    let saved_v = env.vscope.size ();
    for tp in f.type_params {
      env.tscope.push tp.var;
    }
    let new_tps = Vec.mk env.mod_reg;
    for tp in f.type_params {
      new_tps.push (resolve_type_param (env, tp));
    }
    let new_args = Vec.mk env.mod_reg;
    for a in f.args {
      let na = struct FunctionArg {
        id = a.id,
        typ = resolve_type (env, a.typ)
      };
      new_args.push na;
      env.vscope.push a.id;
    }
    let new_ret = resolve_type (env, f.ret_type);
    let body = lower_expr (env, &f.body);
    pop_scope_to (&env.vscope, saved_v);
    pop_scope_to (&env.tscope, saved_t);
    let out = IrFunction.new_fn (f.export_flag, f.id, new_tps, new_args, new_ret, body);
    out.pos <- f.pos;
    out
  }

  fn lower_trait_impl(
    env: &ResolveEnv 'm 'r,
    ti: &AstImpl 'm
  ) -> IrTraitImpl 'm {
    let saved_t = env.tscope.size ();
    for tp in ti.type_params {
      env.tscope.push tp.var;
    }
    let new_tps = Vec.mk env.mod_reg;
    for tp in ti.type_params {
      new_tps.push (resolve_type_param (env, tp));
    }
    let new_type_name = resolve_type (env, ti.type_name);
    let new_methods = Vec.mk env.mod_reg;
    for m in ti.methods {
      let ir_m = lower_function (env, &m);
      new_methods.push (comp_substitute_self_in_function (env.mod_reg, &ir_m, &new_type_name));
    }
    let out = match ti.case_val {
      trait_impl _ => {
        let new_trait = resolve_type (env, ti.trait_type);
        IrTraitImpl.new_trait_impl (new_tps, new_trait, new_type_name, new_methods, ti.pos)
      },
      inherent_impl _ => IrTraitImpl.new_inherent_impl (new_tps, new_type_name, new_methods, ti.pos)
    };
    pop_scope_to (&env.tscope, saved_t);
    out.is_extern <- ti.is_extern;
    out
  }
}
