struct S { x: [3] U8 }
struct T { s: S } default { s = { x = 5 } }
struct U { s: S } default { s = { x = [1, 2] } }
