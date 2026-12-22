implements bapel.compiler.ast

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.region
}

fn ast_desugar_expr ['m: Region](reg: RegionHandle 'm, expr: &AstExpr 'm) -> IrTerm 'm {
  let none_t = Optional.none [IrType 'm] ();
  let pos = expr.pos;
  match expr.data {
    ast_app_term at => {
      let fun = if at.fun.is_set () { ast_desugar_expr (reg, at.fun.as_raw ()) } else { IrTerm.new_unit () };
      let arg = if at.arg.is_set () { ast_desugar_expr (reg, at.arg.as_raw ()) } else { IrTerm.new_unit () };
      IrTerm.new_app_term (reg, fun, arg, none_t, pos)
    },
    ast_app_type at => {
      let fun = if at.fun.is_set () { ast_desugar_expr (reg, at.fun.as_raw ()) } else { IrTerm.new_unit () };
      IrTerm.new_app_type (reg, fun, at.arg, none_t, pos)
    },
    ast_assign a => {
      let ret = if a.ret.is_set () { ast_desugar_expr (reg, a.ret.as_raw ()) } else { IrTerm.new_unit () };
      let arg = if a.arg.is_set () { ast_desugar_expr (reg, a.arg.as_raw ()) } else { IrTerm.new_unit () };
      IrTerm.new_assign (reg, arg, ret, none_t, pos)
    },
    ast_block exprs => {
      let terms = Vec.mk ['m, IrTerm 'm] reg;
      for e in exprs {
        terms.push (ast_desugar_expr (reg, &e));
      }
      IrTerm.new_block (terms, none_t, pos)
    },
    ast_const lit => {
      let t = IrTerm.new_const lit;
      t.pos <- pos;
      t
    },
    ast_for_in f => {
      let iter_expr = if f.iter.is_set () { ast_desugar_expr (reg, f.iter.as_raw ()) } else { IrTerm.new_unit () };
      let body = if f.body.is_set () { ast_desugar_expr (reg, f.body.as_raw ()) } else { IrTerm.new_unit () };
      let loop_var: String 'm = "_";
      let is_by_ref = false;
      match f.pat {
        pat_var v => { loop_var <- v.name; is_by_ref <- v.by_ref; },
        _ => ()
      }

      // let __it = iter_expr.iter () [or .iter_ptr ()]
      let iter_method: String 'm = if is_by_ref { "iter_ptr" } else { "iter" };
      let iter_proj = IrTerm.new_projection (reg, iter_expr, iter_method, none_t, none_t, pos);
      let iter_call = IrTerm.new_app_term (reg, iter_proj, IrTerm.new_unit (), none_t, pos);
      let it_name: String 'm = "__it";
      let let_it = IrTerm.new_let (reg, it_name, none_t, iter_call, none_t, pos);

      // __it.next ()
      let it_var = IrTerm.new_var it_name;
      it_var.pos <- pos;
      let next_proj = IrTerm.new_projection (reg, it_var, "next", none_t, none_t, pos);
      let next_call = IrTerm.new_app_term (reg, next_proj, IrTerm.new_unit (), none_t, pos);

      // match __it.next () { none _ => break, some <var> => body }
      let arms = Vec.mk ['m, MatchArm 'm (IrTerm 'm)] reg;
      let none_body = IrTerm.new_break (none_t, pos);
      let none_arm: MatchArm 'm (IrTerm 'm) = struct {
        tag = "none",
        arg = "_",
        body = reg.alloc none_body,
        index = Optional.none (),
        by_ref = false
      };
      arms.push none_arm;
      let some_arm: MatchArm 'm (IrTerm 'm) = struct {
        tag = "some",
        arg = loop_var,
        body = reg.alloc body,
        index = Optional.none (),
        by_ref = false
      };
      arms.push some_arm;
      let match_term = IrTerm.new_match (reg, next_call, arms, none_t, pos);

      let loop_v = Vec.mk ['m, IrTerm 'm] reg;
      loop_v.push match_term;
      let loop_block = IrTerm.new_block (loop_v, none_t, pos);
      let loop_term = IrTerm.new_loop (reg, loop_block, none_t, pos);

      let outer_v = Vec.mk ['m, IrTerm 'm] reg;
      outer_v.push let_it;
      outer_v.push loop_term;
      IrTerm.new_block (outer_v, none_t, pos)
    },
    ast_fmt f => {
      let writer_ir = if f.writer.is_set () { ast_desugar_expr (reg, f.writer.as_raw ()) } else { IrTerm.new_unit () };
      let w_name: String 'm = "__w";
      let let_w = IrTerm.new_let (reg, w_name, none_t, writer_ir, none_t, pos);

      let stmts = Vec.mk ['m, IrTerm 'm] reg;
      stmts.push let_w;

      for part in f.parts {
        match part {
          fmt_lit s => {
            let w_var = IrTerm.new_var w_name;
            w_var.pos <- pos;
            let ws_proj = IrTerm.new_projection (reg, w_var, "write_str", none_t, none_t, pos);
            let lit_term = IrTerm.new_const (variant { (IrLiteral 'm) str_lit = s });
            lit_term.pos <- pos;
            let call = IrTerm.new_app_term (reg, ws_proj, lit_term, none_t, pos);
            stmts.push call;
          },
          fmt_expr fe => {
            let val_ir = if fe.expr.is_set () { ast_desugar_expr (reg, fe.expr.as_raw ()) } else { IrTerm.new_unit () };
            let v_name: String 'm = "__v";
            let let_v = IrTerm.new_let (reg, v_name, none_t, val_ir, none_t, pos);
            let v_var = IrTerm.new_var v_name;
            v_var.pos <- pos;
            let fmt_proj = IrTerm.new_projection (reg, v_var, "format", none_t, none_t, pos);
            let w_var = IrTerm.new_var w_name;
            w_var.pos <- pos;
            let spec_term = IrTerm.new_const (variant { (IrLiteral 'm) str_lit = fe.spec });
            spec_term.pos <- pos;
            let fmt_args = Vec.mk ['m, IrTerm 'm] reg;
            fmt_args.push w_var;
            fmt_args.push spec_term;
            let fmt_tuple = IrTerm.new_tuple fmt_args;
            fmt_tuple.pos <- pos;
            let fmt_call = IrTerm.new_app_term (reg, fmt_proj, fmt_tuple, none_t, pos);
            let inner = Vec.mk ['m, IrTerm 'm] reg;
            inner.push let_v;
            inner.push fmt_call;
            inner.push (IrTerm.new_unit ());
            stmts.push (IrTerm.new_block (inner, none_t, pos));
          }
        }
      }

      stmts.push (IrTerm.new_unit ());
      IrTerm.new_block (stmts, none_t, pos)
    },
    ast_for f => {
      let body = if f.body.is_set () { ast_desugar_expr (reg, f.body.as_raw ()) } else { IrTerm.new_unit () };
      if f.cond.is_set () {
        let cond = ast_desugar_expr (reg, f.cond.as_raw ());
        let brk_v = Vec.mk ['m, IrTerm 'm] reg;
        brk_v.push (IrTerm.new_break (none_t, pos));
        let break_block = IrTerm.new_block (brk_v, none_t, pos);
        let ifelse_var: IrTerm 'm = IrTerm.new_var "ifelse";
        ifelse_var.pos <- pos;
        let arg_v = Vec.mk ['m, IrTerm 'm] reg;
        arg_v.push cond;
        arg_v.push body;
        arg_v.push break_block;
        let args = IrTerm.new_tuple arg_v;
        args.pos <- pos;
        let ifelse_term = IrTerm.new_app_term (reg, ifelse_var, args, none_t, pos);
        let loop_v = Vec.mk ['m, IrTerm 'm] reg;
        loop_v.push ifelse_term;
        let loop_body = IrTerm.new_block (loop_v, none_t, pos);
        IrTerm.new_loop (reg, loop_body, none_t, pos)
      } else {
        IrTerm.new_loop (reg, body, none_t, pos)
      }
    },
    ast_break _ => IrTerm.new_break (none_t, pos),
    ast_continue _ => IrTerm.new_continue (none_t, pos),
    ast_try t => {
      let inner = if t.is_set () { ast_desugar_expr (reg, t.as_raw ()) } else { IrTerm.new_unit () };
      IrTerm.new_try (reg, inner, none_t, pos)
    },
    ast_region r => {
      let body = if r.body.is_set () { ast_desugar_expr (reg, r.body.as_raw ()) } else { IrTerm.new_unit () };
      IrTerm.new_region (reg, r.name, r.parent, body, none_t, pos)
    },
    ast_injection inj => {
      let val = if inj.value.is_set () { ast_desugar_expr (reg, inj.value.as_raw ()) } else { IrTerm.new_unit () };
      IrTerm.new_injection (reg, inj.variant_type, inj.tag, val, inj.tag_index, none_t, pos)
    },
    ast_lambda lam => {
      let body = if lam.body.is_set () { ast_desugar_expr (reg, lam.body.as_raw ()) } else { IrTerm.new_unit () };
      IrTerm.new_lambda (reg, lam.arg, body, none_t, pos)
    },
    ast_let lt => {
      let val = if lt.value.is_set () { ast_desugar_expr (reg, lt.value.as_raw ()) } else { IrTerm.new_unit () };
      let vname: String 'm = match lt.pat {
        pat_var v => v.name,
        _ => "_"
      };
      IrTerm.new_let (reg, vname, lt.var_type, val, none_t, pos)
    },
    ast_match m => {
      let term = if m.expr.is_set () { ast_desugar_expr (reg, m.expr.as_raw ()) } else { IrTerm.new_unit () };
      let arms = Vec.mk ['m, MatchArm 'm (IrTerm 'm)] reg;
      for a in m.arms {
        let b = if a.body.is_set () { ast_desugar_expr (reg, a.body.as_raw ()) } else { IrTerm.new_unit () };
        let arm_arg: String 'm = "";
        let arm_by_ref = false;
        match a.pat {
          pat_var v => { arm_arg <- v.name; arm_by_ref <- v.by_ref; },
          _ => ()
        }
        let ma: MatchArm 'm (IrTerm 'm) = struct {
          tag = a.tag,
          arg = arm_arg,
          body = reg.alloc b,
          index = a.index,
          by_ref = arm_by_ref
        };
        arms.push ma;
      }
      IrTerm.new_match (reg, term, arms, none_t, pos)
    },
    ast_projection p => {
      let term = if p.expr.is_set () { ast_desugar_expr (reg, p.expr.as_raw ()) } else { IrTerm.new_unit () };
      IrTerm.new_projection (reg, term, p.label, none_t, none_t, pos)
    },
    ast_return r => {
      let val = if r.is_set () { ast_desugar_expr (reg, r.as_raw ()) } else { IrTerm.new_unit () };
      IrTerm.new_return (reg, val, none_t, pos)
    },
    ast_struct vals => {
      let out = Vec.mk ['m, LabelValue 'm (IrTerm 'm)] reg;
      for lv in vals {
        let v = if lv.value.is_set () { ast_desugar_expr (reg, lv.value.as_raw ()) } else { IrTerm.new_unit () };
        let ilv: LabelValue 'm (IrTerm 'm) = struct { label = lv.label, value = reg.alloc v };
        out.push ilv;
      }
      IrTerm.new_struct (out, none_t, pos)
    },
    ast_tuple elems => {
      let n = elems.size ();
      if n == 1 {
        let e0: AstExpr 'm = elems.get 0;
        let t = ast_desugar_expr (reg, &e0);
        t.pos <- pos;
        t
      } else {
        let out = Vec.mk ['m, IrTerm 'm] reg;
        for e in elems {
          out.push (ast_desugar_expr (reg, &e));
        }
        let t = IrTerm.new_tuple out;
        t.pos <- pos;
        t
      }
    },
    ast_type_abs ta => {
      let body = if ta.body.is_set () { ast_desugar_expr (reg, ta.body.as_raw ()) } else { IrTerm.new_unit () };
      IrTerm.new_type_abs (reg, ta.param, body, none_t, pos)
    },
    ast_var v => {
      let t = IrTerm.new_var v;
      t.pos <- pos;
      t
    }
  }
}

fn ast_desugar_function ['m: Region](reg: RegionHandle 'm, f: &AstFunction 'm) -> IrFunction 'm {
  let body = ast_desugar_expr (reg, &(f.body));
  let out = IrFunction.new_fn (f.export_flag, f.id, f.type_params, f.args, f.ret_type, body);
  out.pos <- f.pos;
  out
}

pub fn ast_desugar_source_file ['m: Region](reg: RegionHandle 'm, sf: &AstSourceFile 'm) -> ParsedFile 'm {
  let decls = Vec.mk ['m, IrDecl 'm] reg;
  let trait_impls = Vec.mk ['m, IrTraitImpl 'm] reg;
  let functions = Vec.mk ['m, IrFunction 'm] reg;

  for s in sf.body {
    match s {
      ast_decl_source d => { decls.push d; () },
      ast_fn_source f => { functions.push (ast_desugar_function (reg, &f)); () },
      ast_trait_source tr => {
        let ir_methods = Vec.mk ['m, IrSignature 'm] reg;
        for m in tr.methods {
          let sig: IrSignature 'm = struct {
            id = m.id,
            type_params = m.type_params,
            args = m.args,
            ret_type = m.ret_type
          };
          ir_methods.push sig;
        }
        let d = IrDecl.new_trait (tr.id, tr.type_params, ir_methods, tr.export_flag, tr.pos);
        decls.push d;
        ()
      },
      ast_impl_source im => {
        let ir_methods = Vec.mk ['m, IrFunction 'm] reg;
        for m in im.methods {
          ir_methods.push (ast_desugar_function (reg, &m));
        }
        let ti = match im.case_val {
          trait_impl _ => IrTraitImpl.new_trait_impl (im.type_params, im.trait_type, im.type_name, ir_methods, im.pos),
          inherent_impl _ => IrTraitImpl.new_inherent_impl (im.type_params, im.type_name, ir_methods, im.pos)
        };
        ti.is_extern <- im.is_extern;
        trait_impls.push ti;
        ()
      }
    }
  }

  let pf: ParsedFile 'm = struct {
    module_id = sf.module_id,
    file_imports = sf.file_imports,
    file_impls = sf.file_impls,
    file_flags = sf.file_flags,
    decls = decls,
    trait_impls = trait_impls,
    functions = functions
  };
  pf
}
