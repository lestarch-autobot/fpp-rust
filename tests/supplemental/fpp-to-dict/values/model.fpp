# Number, string and aggregate value formatting in the dictionary
dictionary constant ZERO = 0
dictionary constant NEG = -1
dictionary constant U64_MAX = 0xFFFFFFFFFFFFFFFF
dictionary constant I64_MIN = -9223372036854775808
dictionary constant BIG = 123456789012345678901234567890
dictionary constant F_ONE = 1.0
dictionary constant F_NEG_ZERO = -0.0
dictionary constant F_TENTH = 0.1
dictionary constant F_THIRD = 1.0 / 3.0
dictionary constant F_MILLI = 0.001
dictionary constant F_SMALL = 0.0001
dictionary constant F_TINY = 1.0e-300
dictionary constant F_MIN = 4.9e-324
dictionary constant F_E7 = 10000000.0
dictionary constant F_BELOW_E7 = 9999999.0
dictionary constant F_E10 = 1.0e10
dictionary constant F_E21 = 1.0e21
dictionary constant F_HUGE = 1.7976931348623157e308
dictionary constant F_MIXED = 123456789.125
dictionary constant F_PI = 3.141592653589793
dictionary constant F_SUM = 0.1 + 0.2
dictionary constant F_INT_DIV = 7 / 2
dictionary constant F_NEG = -2.5e-5
dictionary constant F_FROM_INT = 3 * 1.5
dictionary constant B_TRUE = true
dictionary constant B_FALSE = false
dictionary constant S_EMPTY = ""
dictionary constant S_ESCAPES = "quote \" backslash \\ end"
dictionary constant S_MULTI = """
  line one
    line "two"
  tab	here / slash é ü 日本
  """
@ An annotated constant
@ with two lines
dictionary constant ANNOTATED = 1 @< and a post annotation

@ Array of floats
dictionary array FloatArray = [3] F64 default [ 1.0, 2.5e-3, 1.0e100 ] format "{.3f}"
dictionary array F32Array = [2] F32 default [ 0.1, 16777217.0 ]
dictionary array StringArray = [2] string size 16 default [ "a", "b\\" ]
dictionary array BoolArray = [2] bool
dictionary array ArrayOfArrays = [2] FloatArray
dictionary array I8Array = [4] I8 default -128
dictionary array U64Array = [1] U64 default [ 0xFFFFFFFFFFFFFFFF ]

@ An enum
dictionary enum Color : I16 {
  @ Red
  RED = -5 @< post red
  GREEN = 0
  BLUE = 32767
} default BLUE

dictionary enum Implicit { A, B, C }

dictionary struct Inner {
  @ member x
  x: F32 format "{.2e}"
  y: [3] Color
  z: string size 4
} default { x = 1.5, z = "abcd" }

@ Outer struct
dictionary struct Outer {
  zeta: Inner
  alpha: [2] Inner @< post alpha
  mid: bool
  e: Implicit
  a: ArrayOfArrays
  f64: F64
  i64: I64
  u8: U8
} default { i64 = -9223372036854775808, f64 = 1.0e-7, mid = true }

dictionary type AliasOfAlias = AliasOfStruct
dictionary type AliasOfStruct = Outer
dictionary type AliasOfString = string size 7
dictionary type AliasOfF32 = F32
dictionary constant ENUM_CONST = Color.RED
dictionary constant EXPR = (1 + 2) * 3 - 4
dictionary constant F_EXPR = 1 / 4.0

module M {
  module N {
    dictionary constant QUALIFIED = Color.BLUE
    dictionary enum E { X = 1 }
  }
}

deployment topology Values {

}

system ValuesSystem: Values
