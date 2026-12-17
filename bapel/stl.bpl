module bapel.stl

imports {
  bapel.core
}

impls {
  "stl_memory.h"
  "stl_string.h"
  "stl_vector.h"
}

pub type stl::string
pub type stl::vector ['a]
pub type SharedPtr ['a]
pub type UniquePtr ['a]

impl stl::string {
  fn empty(s: &Self) -> bool {
    StringImpl::empty s
  }
  fn front(s: &Self) -> i8 {
    StringImpl::front s
  }
  fn at(s: &Self, i: i64) -> i8 {
    StringImpl::at (s, i)
  }
  fn size(s: &Self) -> i64 {
    StringImpl::size s
  }
  fn view(s: &Self) -> String Global {
    StringImpl::view s
  }
  fn from_view ['r: Region](v: String 'r) -> stl::string {
    StringImpl::from_view v
  }
  fn from_char(c: i8) -> stl::string {
    StringImpl::from_char c
  }
  fn concat(a: &Self, b: &stl::string) -> stl::string {
    StringImpl::concat (a, b)
  }
  fn append ['r: Region](s: &Self, other: String 'r) -> () {
    StringImpl::append (s, other)
  }
  fn push_back(s: &Self, c: i8) -> () {
    StringImpl::push_back (s, c)
  }
  fn reserve(s: &Self, cap: i64) -> () {
    StringImpl::reserve (s, cap)
  }
  fn substr(s: &Self, pos: i64, len: i64) -> stl::string {
    StringImpl::substr (s, pos, len)
  }
  fn find(s: &Self, target: &stl::string, pos: i64) -> i64 {
    StringImpl::find (s, target, pos)
  }
  // TODO: rfind should return an Optional i64 instead.
  fn rfind(s: &Self, target: &stl::string) -> i64 {
    StringImpl::rfind (s, target)
  }
  fn replace(s: &Self, pos: i64, count: i64, to: &stl::string) -> stl::string {
    StringImpl::replace (s, pos, count, to)
  }
  fn starts_with(s: &Self, pref: &stl::string) -> bool {
    StringImpl::starts_with (s, pref)
  }
  fn ends_with(s: &Self, suff: &stl::string) -> bool {
    StringImpl::ends_with (s, suff)
  }
  fn trim_prefix(s: &Self, pref: &stl::string) -> bool {
    if stl::string::starts_with (s, pref) {
      Ptr::set (s, stl::string::substr (s, stl::string::size pref, stl::string::size s - stl::string::size pref));
      return true
    }
    false
  }
  fn trim_suffix(s: &Self, suff: &stl::string) -> bool {
    if stl::string::ends_with (s, suff) {
      Ptr::set (s, stl::string::substr (s, 0, stl::string::size s - stl::string::size suff));
      return true
    }
    false
  }
}

impl ['a] (stl::vector 'a) {
  fn mk() -> stl::vector 'a {
    VectorImpl::mk ()
  }
  fn push_back(v: &Self, val: 'a) -> () {
    VectorImpl::push_back (v, val)
  }
  fn pop_back(v: &Self) -> () {
    VectorImpl::pop_back v
  }
  fn size(v: &Self) -> i64 {
    VectorImpl::size v
  }
  fn get(v: &Self, index: i64) -> 'a {
    VectorImpl::get (v, index)
  }
  fn get_ptr(v: &Self, index: i64) -> &'a {
    VectorImpl::get_ptr (v, index)
  }
  fn set_at(v: &Self, index: i64, val: 'a) -> () {
    VectorImpl::set (v, index, val)
  }
  fn sort(v: &Self) -> () {
    VectorImpl::sort v
  }
  fn dedup(v: &Self) -> () {
    VectorImpl::dedup v
  }
}
impl ['a] (SharedPtr 'a) {
  fn make_shared(val: 'a) -> SharedPtr 'a {
    SharedPtrImpl::make_shared val
  }
  fn null() -> SharedPtr 'a {
    SharedPtrImpl::null ()
  }
  fn is_null(ptr: &Self) -> bool {
    SharedPtrImpl::is_null ptr
  }
  fn get(ptr: &Self) -> &'a {
    SharedPtrImpl::get ptr
  }
  fn use_count(ptr: &Self) -> i64 {
    SharedPtrImpl::use_count ptr
  }
}

impl ['a] (UniquePtr 'a) {
  fn make_unique(val: 'a) -> UniquePtr 'a {
    UniquePtrImpl::make_unique val
  }
  fn null() -> UniquePtr 'a {
    UniquePtrImpl::null ()
  }
  fn is_null(ptr: &Self) -> bool {
    UniquePtrImpl::is_null ptr
  }
  fn get(ptr: &Self) -> &'a {
    UniquePtrImpl::get ptr
  }
  fn reset(ptr: &Self) -> () {
    UniquePtrImpl::reset ptr
  }
}



