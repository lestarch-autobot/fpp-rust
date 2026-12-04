enum E { X = 1, Y = 2 }
struct S { x: E }
constant a = { x = E.X }
@ An array whose default value prints like the default of its element type
array A = [3] S default [ a, a, a ]
array B = [2] S
array C = [2] E default [ E.Y, E.Y ]
array D = [2] E default [ E.X, E.X ]
