implements bapel.compiler.ts

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}

pub type AliasBindData ['m: Region] = struct {
  name: stl::string,
  typ: IrType 'm
}

pub type ConstBindData ['m: Region] = struct {
  name: stl::string,
  kind: IrKind 'm
}

pub type ScopeBindData = struct {
  level: i64
}

pub type TermDeclBindData ['m: Region] = struct {
  name: stl::string,
  typ: IrType 'm
}

pub type TermDefBindData ['m: Region] = struct {
  name: stl::string,
  typ: IrType 'm
}

pub type TypeParamBindData ['m: Region] = struct {
  name: stl::string,
  kind: IrKind 'm,
  bounds: Vec 'm (IrType 'm)
}

pub type TraitBindData ['m: Region] = struct {
  name: stl::string,
  type_params: stl::vector (TypeParam 'm (IrType 'm)),
  methods: stl::vector (IrSignature 'm)
}

pub type TraitImplBindData ['m: Region] = struct {
  type_params: stl::vector (TypeParam 'm (IrType 'm)),
  trait_type: IrType 'm,
  type_name: IrType 'm,
  methods: stl::vector (IrFunction 'm)
}

pub type RegionBindData = struct {
  name: stl::string,
  parent: stl::string
}

pub type Binding ['m: Region] = variant {
  alias_bind AliasBindData 'm,
  const_bind ConstBindData 'm,
  region_bind RegionBindData,
  scope_bind ScopeBindData,
  term_decl_bind TermDeclBindData 'm,
  term_def_bind TermDefBindData 'm,
  type_param_bind TypeParamBindData 'm,
  trait_bind TraitBindData 'm,
  trait_impl_bind TraitImplBindData 'm
}

impl ['m: Region] Binding 'm {
  fn new_alias(name: stl::string, typ: IrType 'm) -> Binding 'm {
    variant { (Binding 'm) alias_bind = struct { name = name, typ = typ } }
  }

  fn new_const(name: stl::string, kind: IrKind 'm) -> Binding 'm {
    variant { (Binding 'm) const_bind = struct { name = name, kind = kind } }
  }

  fn new_region(name: stl::string, parent: stl::string) -> Binding 'm {
    variant { (Binding 'm) region_bind = struct { name = name, parent = parent } }
  }

  fn new_scope(level: i64) -> Binding 'm {
    variant { (Binding 'm) scope_bind = struct { level = level } }
  }

  fn new_term_decl(name: stl::string, typ: IrType 'm) -> Binding 'm {
    variant { (Binding 'm) term_decl_bind = struct { name = name, typ = typ } }
  }

  fn new_term_def(name: stl::string, typ: IrType 'm) -> Binding 'm {
    variant { (Binding 'm) term_def_bind = struct { name = name, typ = typ } }
  }

  fn new_type_param(name: stl::string, kind: IrKind 'm, bounds: Vec 'm (IrType 'm)) -> Binding 'm {
    variant { (Binding 'm) type_param_bind = struct { name = name, kind = kind, bounds = bounds } }
  }

  fn new_tvar(reg: RegionHandle 'm, name: stl::string) -> Binding 'm {
    Binding::new_type_param (name, IrKind::new_type (), Vec::mk ['m, IrType 'm] reg)
  }

  fn new_trait(name: stl::string, type_params: stl::vector (TypeParam 'm (IrType 'm)), methods: stl::vector (IrSignature 'm)) -> Binding 'm {
    variant { (Binding 'm) trait_bind = struct { name = name, type_params = type_params, methods = methods } }
  }

  fn new_trait_impl(
    type_params: stl::vector (TypeParam 'm (IrType 'm)),
    trait_type: IrType 'm,
    type_name: IrType 'm,
    methods: stl::vector (IrFunction 'm)
  ) -> Binding 'm {
    variant { (Binding 'm) trait_impl_bind = struct {
      type_params = type_params,
      trait_type = trait_type,
      type_name = type_name,
      methods = methods
    } }
  }

  fn is_scope(self: &Self) -> bool {
    match *self {
      scope_bind _ => true,
      _ => false
    }
  }

  fn is_alias(self: &Self) -> bool {
    match *self {
      alias_bind _ => true,
      _ => false
    }
  }

  fn is_const(self: &Self) -> bool {
    match *self {
      const_bind _ => true,
      _ => false
    }
  }

  fn is_term_decl(self: &Self) -> bool {
    match *self {
      term_decl_bind _ => true,
      _ => false
    }
  }

  fn is_term_def(self: &Self) -> bool {
    match *self {
      term_def_bind _ => true,
      _ => false
    }
  }

  fn is_type_param(self: &Self) -> bool {
    match *self {
      type_param_bind _ => true,
      _ => false
    }
  }

  fn is_trait(self: &Self) -> bool {
    match *self {
      trait_bind _ => true,
      _ => false
    }
  }

  fn is_trait_impl(self: &Self) -> bool {
    match *self {
      trait_impl_bind _ => true,
      _ => false
    }
  }
}
