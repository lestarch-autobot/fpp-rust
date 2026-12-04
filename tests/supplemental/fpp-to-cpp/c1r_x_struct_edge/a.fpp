type T
enum E { A, B }
struct S1 { a: [3] string size 2, b: [2] T, c: [1] F32 format "{.1f}", d: [2] bool } default { a = "q", c = 0.1 }
struct S2 { a: S1, b: [2] S1 }
struct S3 { x: F32, y: F64 } default { x = 0.1, y = 0.1 }
struct S4 { x: F32, y: F64 } default { x = 16777217, y = 9007199254740993 }
struct S5 { x: F32, y: F64 } default { x = 1e39, y = 1e-46 }
struct S6 { x: F32, y: F64 } default { x = 1e-46, y = 1/3.0 }
struct S7 { class: U8, int: U8, S7: U8 format "{x}", operator: [2] U8 }
struct S8 { a: U8 format "{}%", b: U8 format "%s{}", c: U8 format "{{}}{}", d: F32 format "{f}", e: F64 format "{.0e}", f: I8 format "{c}", g: U64 format "{x}", h: I64 format "{o}", i: U16 format "{d}" }
struct S9 { e: E, es: [2] E } default { e = E.B, es = [E.B, E.A] }
struct S10 { s: string size 1 } default { s = "toolong" }
struct S11 { @ a
a: U8, @ b
b: U8 @< post b
}
struct S12 { a: [2] S9, b: [2] S3 } default { b = [{x = 1}, {y = 2}] }
