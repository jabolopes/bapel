implements bapel.compiler.ts

imports {
  bapel.collections
  bapel.core
  bapel.region
}

scope ['m: Region, 'r: Region] {
type RenameContext = struct {
  left: Vec 'r (String 'm),
  right: Vec 'r (String 'm)
}

impl RenameContext 'm 'r {
  fn mk(reg: RegionHandle 'r) -> RenameContext 'm 'r {
    struct (RenameContext 'm 'r) {
      left = Vec.mk reg,
      right = Vec.mk reg
    }
  }

  fn is_empty(self: &Self) -> bool {
    self.left.size () == 0
  }

  fn is_identity(self: &Self) -> bool {
    for i in Range.mk (0, self.left.size ()) {
      if self.left.get i != self.right.get i {
        return false;
      }
    }
    true
  }

  fn push(self: &Self, lv: String 'm, rv: String 'm) -> () {
    self.left.push lv;
    self.right.push rv;
  }

  fn pop(self: &Self) -> () {
    self.left.pop_back ();
    self.right.pop_back ();
  }

  fn swapped(self: &Self) -> RenameContext 'm 'r {
    struct RenameContext {
      left = self.right,
      right = self.left
    }
  }

  fn lookup_left(self: &Self, v: &String 'm) -> i64 {
    let i = self.left.size () - 1;
    for i >= 0 {
      if self.left.get i == *v {
        return i;
      }
      i <- i - 1;
    }
    -1
  }

  fn lookup_right(self: &Self, v: &String 'm) -> i64 {
    let i = self.right.size () - 1;
    for i >= 0 {
      if self.right.get i == *v {
        return i;
      }
      i <- i - 1;
    }
    -1
  }

  fn vars_equal(self: &Self, lv: &String 'm, rv: &String 'm) -> bool {
    let ll = self.lookup_left lv;
    let rl = self.lookup_right rv;
    if ll >= 0 || rl >= 0 {
      return ll == rl;
    }
    *lv == *rv
  }
}
}
