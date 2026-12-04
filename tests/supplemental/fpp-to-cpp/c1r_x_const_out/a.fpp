constant u64max = 18446744073709551615
constant i64min = -9223372036854775808
constant i64min1 = -9223372036854775809
constant u64over = 18446744073709551616
constant neg = -1
constant t = true
constant f = false
constant s1 = "??/ trigraph ??= %d %s \t tab"
constant s2 = "a\nb"
constant s3 = """
  multi
    line "quoted" \\ \"
  end
"""
constant s4 = "\\n"
constant s5 = "é ☃ 𝄞 \u00e9"
constant s6 = ""
constant s7 = "/* comment */ // x"
constant fl1 = 1.0
constant fl2 = -1.5e-10
constant fl3 = 1e400
constant fl4 = 1e400 - 1e400
constant fl5 = -1e400
constant arr = [1, 2]
constant st = { a = 1 }
enum E { A, B }
constant en = E.B
constant en2 = E.B + 0
module M { constant t = true
  module N { constant t = M.t } }
