implements bapel.compiler.ts

imports {
  bapel.core
  bapel.stl
  bapel.compiler.ir
}

pub type AliasBindData = struct {
  name: String,
  typ: IrType
}

pub type ConstBindData = struct {
  name: String,
  kind: IrKind
}

pub type ScopeBindData = struct {
  level: i64
}

pub type TermDeclBindData = struct {
  name: String,
  typ: IrType
}

pub type TermDefBindData = struct {
  name: String,
  typ: IrType
}

pub type TypeParamBindData = struct {
  name: String,
  kind: IrKind,
  bounds: Vector IrType
}

pub type TraitBindData = struct {
  name: String,
  type_params: Vector (TypeParam IrType),
  methods: Vector IrSignature
}

pub type TraitImplBindData = struct {
  type_params: Vector (TypeParam IrType),
  trait_type: IrType,
  type_name: IrType,
  methods: Vector IrFunction
}

pub type RegionBindData = struct {
  name: String,
  parent: String
}

pub type Binding = variant {
  alias_bind AliasBindData,
  const_bind ConstBindData,
  region_bind RegionBindData,
  scope_bind ScopeBindData,
  term_decl_bind TermDeclBindData,
  term_def_bind TermDefBindData,
  type_param_bind TypeParamBindData,
  trait_bind TraitBindData,
  trait_impl_bind TraitImplBindData
}

impl Binding {
  fn new_alias(name: String, typ: IrType) -> Binding {
    variant { Binding alias_bind = struct { name = name, typ = typ } }
  }

  fn new_const(name: String, kind: IrKind) -> Binding {
    variant { Binding const_bind = struct { name = name, kind = kind } }
  }

  fn new_region(name: String, parent: String) -> Binding {
    variant { Binding region_bind = struct { name = name, parent = parent } }
  }

  fn new_scope(level: i64) -> Binding {
    variant { Binding scope_bind = struct { level = level } }
  }

  fn new_term_decl(name: String, typ: IrType) -> Binding {
    variant { Binding term_decl_bind = struct { name = name, typ = typ } }
  }

  fn new_term_def(name: String, typ: IrType) -> Binding {
    variant { Binding term_def_bind = struct { name = name, typ = typ } }
  }

  fn new_type_param(name: String, kind: IrKind, bounds: Vector IrType) -> Binding {
    variant { Binding type_param_bind = struct { name = name, kind = kind, bounds = bounds } }
  }

  fn new_tvar(name: String) -> Binding {
    Binding::new_type_param (name, IrKind::new_type (), Vector::mk [IrType] ())
  }

  fn new_trait(name: String, type_params: Vector (TypeParam IrType), methods: Vector IrSignature) -> Binding {
    variant { Binding trait_bind = struct { name = name, type_params = type_params, methods = methods } }
  }

  fn new_trait_impl(
    type_params: Vector (TypeParam IrType),
    trait_type: IrType,
    type_name: IrType,
    methods: Vector IrFunction
  ) -> Binding {
    variant { Binding trait_impl_bind = struct {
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
