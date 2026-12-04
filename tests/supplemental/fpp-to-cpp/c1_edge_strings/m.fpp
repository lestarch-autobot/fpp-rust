constant s0 = ""
constant s1 = "a\"b"
constant s2 = "a\\b"
constant s3 = "tab	tab"
constant s4 = "é ü 日本語 😀"
constant s5 = """
multi
  line "quoted" \q \"
"""
constant s6 = "\n \t \x \0 \\\" %d %s {} {{"
constant s7 = "trigraph ??/ ??= /* */ //"
constant s8 = """a"""
constant s9 = """
"""
array AS = [2] string default ["é", """
  x
   y
  """]
struct S { s: string format "é {} \" \\ %%", t: string } default { s = "\\", t = "\"" }
enum E { A }
struct S2 { e: E format "日本 {}" , u: [3] U8 format "\t{x}\n" }
