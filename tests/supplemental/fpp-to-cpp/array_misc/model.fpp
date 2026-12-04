constant FW_FIXED_LENGTH_STRING_SIZE = 40
type FwSizeStoreType = U16
constant n = 2
type Abs
type T = U16
enum E { A, B }
@ Pre annotation
@ on two lines
array F32s = [3] F32 default [ 1.5, -2.0, 1.0e10 ] format "{.3f} m" @< Post annotation
array F64s = [n + 1] F64 format "{e}"
array Bools = [1] bool default [ true ]
array U64s = [2] U64 default [ 0xFFFFFFFFFFFFFFFF, 1 ] format "{x}"
array I64s = [2] I64 default [ -9223372036854775808, 9223372036854775807 ] format "{d}"
array Chars = [2] U8 format "{c}"
array Octal = [2] U32 format "{o} octal"
array Strings = [2] string size 8 default [ "a\"b", "c\\d" ] format "<{}>"
array DefaultStrings = [2] string
array AbsArr = [2] Abs
array Aliases = [2] T default [ 1, 2 ]
array Enums = [2] E default [ E.B, E.A ]
module M {
  array Nested = [2] F32s
  array NestedStrings = [2] Strings
  array NestedDefault = [2] Aliases default [ [ 3, 4 ], [ 5, 6 ] ]
}
