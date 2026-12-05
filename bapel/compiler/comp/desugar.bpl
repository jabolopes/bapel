implements bapel.compiler.comp

imports {
  bapel.core
  bapel.stl
  bapel.compiler.ir
}

fn sub_type_params(
  params: &Vector (TypeParam IrType),
  source: &IrType,
  target: &IrType
) -> Vector (TypeParam IrType) {
  let out: Vector (TypeParam IrType) = Vector::mk [TypeParam IrType] ();
  let n: i64 = params.size ();
  let i: i64 = 0;
  for i < n {
    let tp: TypeParam IrType = params.get i;
    let new_bounds: Vector IrType = Vector::mk [IrType] ();
    let bn: i64 = tp.bounds.size ();
    let bi: i64 = 0;
    for bi < bn {
      let b: IrType = tp.bounds.get bi;
      new_bounds.push_back (ir_substitute_type (&b, source, target));
      bi <- bi + 1;
    }
    out.push_back (struct {
      var = tp.var,
      kind = tp.kind,
      bounds = new_bounds
    });
    i <- i + 1;
  }
  out
}

fn sub_args(
  args: &Vector FunctionArg,
  source: &IrType,
  target: &IrType
) -> Vector FunctionArg {
  let out: Vector FunctionArg = Vector::mk [FunctionArg] ();
  let n: i64 = args.size ();
  let i: i64 = 0;
  for i < n {
    let a: FunctionArg = args.get i;
    out.push_back (struct {
      id = a.id,
      typ = ir_substitute_type (&a.typ, source, target)
    });
    i <- i + 1;
  }
  out
}

pub fn comp_substitute_self_in_function(fn_: &IrFunction, self_type: &IrType) -> IrFunction {
  let self_name: IrType = IrType::new_name (String::from_view "Self");
  let new_tps: Vector (TypeParam IrType) = sub_type_params (&(*fn_).type_params, &self_name, self_type);
  let new_args: Vector FunctionArg = sub_args (&(*fn_).args, &self_name, self_type);
  let new_ret: IrType = ir_substitute_type (&(*fn_).ret_type, &self_name, self_type);
  let new_body: IrTerm = ir_substitute_type_in_term (&(*fn_).body, &self_name, self_type);
  struct {
    id = (*fn_).id,
    type_params = new_tps,
    args = new_args,
    ret_type = new_ret,
    body = new_body,
    export_flag = (*fn_).export_flag,
    pos = (*fn_).pos
  }
}

pub fn comp_desugar_trait_decl(d: &IrDecl) -> IrDecl {
  match (*d).data {
    trait_decl td => {
      let self_name: IrType = IrType::new_name (String::from_view "Self");
      let self_var: IrType = IrType::new_var (String::from_view "Self");
      let new_tps: Vector (TypeParam IrType) = sub_type_params (&td.type_params, &self_name, &self_var);
      let new_methods: Vector IrSignature = Vector::mk [IrSignature] ();
      let nm: i64 = td.methods.size ();
      let i: i64 = 0;
      for i < nm {
        let m: IrSignature = td.methods.get i;
        new_methods.push_back (struct {
          id = m.id,
          type_params = sub_type_params (&m.type_params, &self_name, &self_var),
          args = sub_args (&m.args, &self_name, &self_var),
          ret_type = ir_substitute_type (&m.ret_type, &self_name, &self_var)
        });
        i <- i + 1;
      }
      IrDecl::new_trait (td.id, new_tps, new_methods, (*d).export_flag, (*d).pos)
    },
    _ => *d
  }
}
