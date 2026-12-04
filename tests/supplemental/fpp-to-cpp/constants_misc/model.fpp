enum E { A = 3, B = 4 }
constant t = true
constant f = false
constant big = 0xFFFFFFFFFFFFFFFF
constant bigger = 18446744073709551616
constant neg = -9223372036854775808
constant sum = 1 + 2 * 3 - 4 / 2
constant e = E.B
constant pi = 3.14159
constant tiny = 1.0e-10
constant huge = 1.0e21
constant negf = -0.5
constant whole = 2.0
constant third = 1.0 / 3
@ Characters that C++ must escape
constant s = "quote \" backslash \\ done"
constant multi = """
  first line
  second "line"
"""
constant empty = ""
constant arr = [ 1, 2 ]
constant st = { x = 1 }
module M {
  @ Pre
  constant a = 1 @< Post
  module N {
    constant b = M.a + 1
    constant c = "nested"
    constant d = 0.25
    constant g = true
  }
}
