enum E { A = 1, B = 2 }
constant a = E.B * 1.5
struct S { x: F64 } default { x = a }
