struct S { x: [n] U8 }
constant n = 2
struct T { s: S } default { s = { x = [n, n] } }
