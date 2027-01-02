implements bapel.compiler.ast

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.region
}

fn write_indent ['r: Region](sb: &StringBuilder 'r, depth: i64) -> () {
  for _ in Range.mk (0, depth) {
    sb.append "  ";
  }
}

scope ['m: Region, 'r: Region] {
  fn dump_pattern(sb: &StringBuilder 'r, pat: &AstPattern 'm) -> () {
    match *pat {
      pat_var v => {
        sb.append "(PatVar ";
        if v.by_ref { sb.append "&"; () }
        sb.append v.name;
        sb.append ")";
      },
      pat_tuple elems => {
        sb.append "(PatTuple";
        for e in elems {
          sb.append " ";
          let p: AstPattern 'm = e;
          dump_pattern (sb, &p);
        }
        sb.append ")";
      },
      pat_struct fields => {
        sb.append "(PatStruct";
        for f in fields {
          sb.append " (";
          sb.append f.field;
          sb.append " ";
          let p: AstPattern 'm = f.pat;
          dump_pattern (sb, &p);
          sb.append ")";
        }
        sb.append ")";
      }
    }
  }

  fn dump_expr(reg: RegionHandle 'r, sb: &StringBuilder 'r, expr: &AstExpr 'm, depth: i64) -> () {
    write_indent (sb, depth);
    match expr.data {
      ast_var v => {
        sb.append "(Var \"";
        sb.append v;
        sb.append "\")\n";
      },
      ast_const lit => {
        sb.append "(Const ";
        lit.format (sb, "");
        sb.append ")\n";
      },
      ast_break _ => {
        sb.append "(Break)\n";
      },
      ast_continue _ => {
        sb.append "(Continue)\n";
      },
      ast_app_term at => {
        sb.append "(AppTerm\n";
        if at.fun.is_set () { dump_expr (reg, sb, at.fun.as_raw (), depth + 1); }
        if at.arg.is_set () { dump_expr (reg, sb, at.arg.as_raw (), depth + 1); }
        write_indent (sb, depth);
        sb.append ")\n";
      },
      ast_app_type at => {
        sb.append "(AppType ";
        at.arg.format (sb, "");
        sb.append "\n";
        if at.fun.is_set () { dump_expr (reg, sb, at.fun.as_raw (), depth + 1); }
        write_indent (sb, depth);
        sb.append ")\n";
      },
      ast_assign a => {
        sb.append "(Assign\n";
        if a.ret.is_set () { dump_expr (reg, sb, a.ret.as_raw (), depth + 1); }
        if a.arg.is_set () { dump_expr (reg, sb, a.arg.as_raw (), depth + 1); }
        write_indent (sb, depth);
        sb.append ")\n";
      },
      ast_block exprs => {
        sb.append "(Block\n";
        for e in exprs {
          dump_expr (reg, sb, &e, depth + 1);
        }
        write_indent (sb, depth);
        sb.append ")\n";
      },
      ast_injection inj => {
        sb.append "(Injection ";
        inj.variant_type.format (sb, "");
        sb.append " ";
        sb.append inj.tag;
        sb.append "\n";
        if inj.value.is_set () { dump_expr (reg, sb, inj.value.as_raw (), depth + 1); }
        write_indent (sb, depth);
        sb.append ")\n";
      },
      ast_lambda lam => {
        sb.append "(Lambda ";
        sb.append lam.arg_id;
        if lam.arg_type is some t {
          sb.append " : ";
          t.format (sb, "");
        }
        if lam.captures.size () > 0 {
          sb.append " [";
          let cn = lam.captures.size ();
          for ci in Range.mk (0, cn) {
            if ci > 0 { sb.append ", "; () }
            let c = lam.captures.get ci;
            if c.by_ref { sb.append "&"; () }
            sb.append c.var;
          }
          sb.append "]";
        }
        sb.append "\n";
        if lam.body.is_set () { dump_expr (reg, sb, lam.body.as_raw (), depth + 1); }
        write_indent (sb, depth);
        sb.append ")\n";
      },
      ast_let lt => {
        sb.append "(Let ";
        dump_pattern (sb, &lt.pat);
        if lt.var_type is some t {
          sb.append " : ";
          t.format (sb, "");
        }
        sb.append "\n";
        if lt.value.is_set () { dump_expr (reg, sb, lt.value.as_raw (), depth + 1); }
        write_indent (sb, depth);
        sb.append ")\n";
      },
      ast_match m => {
        sb.append "(Match\n";
        if m.expr.is_set () { dump_expr (reg, sb, m.expr.as_raw (), depth + 1); }
        for arm in m.arms {
          write_indent (sb, depth + 1);
          sb.append "(Arm ";
          sb.append arm.tag;
          sb.append " ";
          dump_pattern (sb, &arm.pat);
          sb.append "\n";
          if arm.body.is_set () { dump_expr (reg, sb, arm.body.as_raw (), depth + 2); }
          write_indent (sb, depth + 1);
          sb.append ")\n";
        }
        write_indent (sb, depth);
        sb.append ")\n";
      },
      ast_projection p => {
        sb.append "(Proj .";
        sb.append p.label;
        sb.append "\n";
        if p.expr.is_set () { dump_expr (reg, sb, p.expr.as_raw (), depth + 1); }
        write_indent (sb, depth);
        sb.append ")\n";
      },
      ast_return r => {
        sb.append "(Return\n";
        if r.is_set () { dump_expr (reg, sb, r.as_raw (), depth + 1); }
        write_indent (sb, depth);
        sb.append ")\n";
      },
      ast_struct st => {
        sb.append "(Struct";
        if st.type_name is some tn {
          sb.append " ";
          tn.format (sb, "");
        }
        sb.append "\n";
        for lv in st.values {
          write_indent (sb, depth + 1);
          sb.append "(Field ";
          sb.append lv.label;
          sb.append "\n";
          if lv.value.is_set () { dump_expr (reg, sb, lv.value.as_raw (), depth + 2); }
          write_indent (sb, depth + 1);
          sb.append ")\n";
        }
        write_indent (sb, depth);
        sb.append ")\n";
      },
      ast_tuple elems => {
        if elems.size () == 0 {
          sb.append "(Unit)\n";
        } else {
          sb.append "(Tuple\n";
          for e in elems {
            dump_expr (reg, sb, &e, depth + 1);
          }
          write_indent (sb, depth);
          sb.append ")\n";
        }
      },
      ast_type_abs ta => {
        sb.append "(TypeAbs '";
        sb.append ta.param.var;
        sb.append "\n";
        if ta.body.is_set () { dump_expr (reg, sb, ta.body.as_raw (), depth + 1); }
        write_indent (sb, depth);
        sb.append ")\n";
      },
      ast_for f => {
        sb.append "(For\n";
        if f.cond.is_set () { dump_expr (reg, sb, f.cond.as_raw (), depth + 1); }
        if f.body.is_set () { dump_expr (reg, sb, f.body.as_raw (), depth + 1); }
        write_indent (sb, depth);
        sb.append ")\n";
      },
      ast_for_in fi => {
        sb.append "(ForIn ";
        dump_pattern (sb, &fi.pat);
        sb.append "\n";
        if fi.iter.is_set () { dump_expr (reg, sb, fi.iter.as_raw (), depth + 1); }
        if fi.body.is_set () { dump_expr (reg, sb, fi.body.as_raw (), depth + 1); }
        write_indent (sb, depth);
        sb.append ")\n";
      },
      ast_try t => {
        sb.append "(Try\n";
        if t.is_set () { dump_expr (reg, sb, t.as_raw (), depth + 1); }
        write_indent (sb, depth);
        sb.append ")\n";
      },
      ast_region rg => {
        sb.append "(Region ";
        sb.append rg.name;
        sb.append " : ";
        sb.append rg.parent;
        sb.append "\n";
        if rg.body.is_set () { dump_expr (reg, sb, rg.body.as_raw (), depth + 1); }
        write_indent (sb, depth);
        sb.append ")\n";
      },
      ast_fmt fm => {
        sb.append "(Fmt\n";
        if fm.writer.is_set () { dump_expr (reg, sb, fm.writer.as_raw (), depth + 1); }
        for part in fm.parts {
          match part {
            fmt_lit s => {
              write_indent (sb, depth + 1);
              sb.append "(FmtLit \"";
              sb.append s;
              sb.append "\")\n";
            },
            fmt_expr fe => {
              write_indent (sb, depth + 1);
              sb.append "(FmtExpr";
              if !(fe.spec.empty ()) {
                sb.append " spec=\"";
                sb.append fe.spec;
                sb.append "\"";
              }
              sb.append "\n";
              if fe.expr.is_set () { dump_expr (reg, sb, fe.expr.as_raw (), depth + 2); }
              write_indent (sb, depth + 1);
              sb.append ")\n";
            }
          }
        }
        write_indent (sb, depth);
        sb.append ")\n";
      },
      ast_is is_e => {
        sb.append "(Is ";
        sb.append is_e.tag;
        sb.append " ";
        dump_pattern (sb, &is_e.pat);
        sb.append "\n";
        if is_e.expr.is_set () { dump_expr (reg, sb, is_e.expr.as_raw (), depth + 1); }
        write_indent (sb, depth);
        sb.append ")\n";
      },
      ast_cond_match arms => {
        sb.append "(CondMatch\n";
        for arm in arms {
          write_indent (sb, depth + 1);
          sb.append "(CondArm\n";
          if arm.cond.is_set () { dump_expr (reg, sb, arm.cond.as_raw (), depth + 2); }
          if arm.body.is_set () { dump_expr (reg, sb, arm.body.as_raw (), depth + 2); }
          write_indent (sb, depth + 1);
          sb.append ")\n";
        }
        write_indent (sb, depth);
        sb.append ")\n";
      }
    }
  }

  fn dump_function(reg: RegionHandle 'r, sb: &StringBuilder 'r, f: &AstFunction 'm, depth: i64) -> () {
    write_indent (sb, depth);
    sb.append "(Fn ";
    if f.export_flag { sb.append "pub "; () }
    sb.append f.id;
    let tpn = f.type_params.size ();
    if tpn > 0 {
      sb.append " [";
      for ti in Range.mk (0, tpn) {
        if ti > 0 { sb.append ", "; () }
        let tp = f.type_params.get ti;
        sb.append "'";
        sb.append tp.var;
        let bn = tp.bounds.size ();
        if bn > 0 {
          sb.append ": ";
          for bi in Range.mk (0, bn) {
            if bi > 0 { sb.append " + "; () }
            let b = tp.bounds.get bi;
            b.format (sb, "");
          }
        }
      }
      sb.append "]";
    }
    sb.append " (";
    let an = f.args.size ();
    for ai in Range.mk (0, an) {
      if ai > 0 { sb.append ", "; () }
      let a = f.args.get ai;
      sb.append a.id;
      sb.append ": ";
      a.typ.format (sb, "");
    }
    sb.append ") -> ";
    f.ret_type.format (sb, "");
    sb.append "\n";
    dump_expr (reg, sb, &f.body, depth + 1);
    write_indent (sb, depth);
    sb.append ")\n";
  }

  fn format_ast_source_file(reg: RegionHandle 'r, sf: &AstSourceFile 'm) -> String 'r {
    let sb = StringBuilder.mk reg;
    sb.append "(SourceFile ";
    match sf.case_val {
      ast_base_file _ => {
        if sf.is_pub { sb.append "pub "; () }
        sb.append "module ";
      },
      ast_impl_file _ => {
        sb.append "implements ";
      }
    }
    sb.append sf.module_id.name;
    sb.append "\n";
    for imp in sf.file_imports {
      sb.append "  (Import ";
      sb.append imp.name;
      sb.append ")\n";
    }
    for im in sf.file_impls {
      sb.append "  (ImplFile \"";
      sb.append im.value;
      sb.append "\")\n";
    }
    for fl in sf.file_flags {
      sb.append "  (Flag \"";
      sb.append fl.value;
      sb.append "\")\n";
    }
    for item in sf.body {
      match item {
        ast_decl_source d => {
          sb.append "  (Decl ";
          sb.append (d.to_bpl_string (reg, false));
          sb.append ")\n";
        },
        ast_fn_source f => {
          dump_function (reg, &sb, &f, 1);
        },
        ast_trait_source tr => {
          sb.append "  (Trait ";
          if tr.export_flag { sb.append "pub "; () }
          sb.append tr.id;
          sb.append "\n";
          for m in tr.methods {
            sb.append "    (Sig ";
            sb.append m.id;
            sb.append " -> ";
            m.ret_type.format (&sb, "");
            sb.append ")\n";
          }
          sb.append "  )\n";
        },
        ast_impl_source im => {
          sb.append "  (Impl ";
          match im.case_val {
            trait_impl _ => {
              im.trait_type.format (&sb, "");
              sb.append " for ";
              im.type_name.format (&sb, "");
            },
            inherent_impl _ => {
              im.type_name.format (&sb, "");
            }
          }
          sb.append "\n";
          for m in im.methods {
            dump_function (reg, &sb, &m, 2);
          }
          sb.append "  )\n";
        }
      }
    }
    sb.append ")\n";
    sb.freeze ()
  }
}
