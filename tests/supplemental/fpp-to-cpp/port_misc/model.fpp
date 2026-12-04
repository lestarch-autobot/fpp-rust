constant FW_FIXED_LENGTH_STRING_SIZE = 40
type FwSizeStoreType = U16
type Abs
type T = U32
type TS = string size 5
enum E { A, B }
array Arr = [2] U8
struct S { x: U32 }
@ No parameters
port Empty
@ Every kind of parameter
port Params(
  @ A primitive
  a: U32
  ref b: U32 @< by reference
  c: string
  ref d: string size 12
  e: E
  ref f: E
  g: Arr
  ref h: S
  i: Abs
  j: T
  k: TS
  l: bool
  m: F64
)
port RetBool -> bool
port RetString(x: U8) -> string
port RetSizedString -> string size 7
port RetAliasString -> TS
port RetEnum(ref x: Arr) -> E
port RetAbs -> Abs
port RetAlias -> T
port RetStruct -> S
module M {
  module N {
    port Nested(s: string size 3, t: string size 3) @< Two strings
  }
}
