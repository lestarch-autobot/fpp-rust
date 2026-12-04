constant a = "\q\"\\\n\t\0\x41"
constant b = "tab	here"
constant c = "%s %d %% \\%"
array A = [2] string default ["\"", "\\"]
struct S { s: string } default { s = "a\"b\\c" }
enum E { A } 
@ annotation with "quotes" and \ backslash and */ and trigraph ??/
constant d = """a
"b"
\"""c"""
