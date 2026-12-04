enum E { X, Y }
struct S0 { x: U8 }
struct S4 { a: U8, b: string, c: [2] U8, d: S0, e: E, f: F32, g: bool } default { a = 1, b = "x\"y", c = [1, 2], d = { x = 9 }, e = E.Y, f = 1.5, g = true }
