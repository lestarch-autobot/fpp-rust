constant FW_FIXED_LENGTH_STRING_SIZE = 40
type FwSizeStoreType = U16
type Abs
enum E { A, B }
array Arr = [2] U8
struct S { x: U32 }
@ Aliases of every primitive type
type AU8 = U8
type AI8 = I8
type AU16 = U16
type AI16 = I16
type AI32 = I32
type AU64 = U64
type AI64 = I64
type AF64 = F64
type ABool = bool
type AString = string
type AString16 = string size 16
module M {
  type AA = AU8 @< An alias of an alias
  module N {
    type AAbs = Abs
    type AE = E
    type AArr = Arr
    type AS = S
    type AAA = M.AA
  }
}
