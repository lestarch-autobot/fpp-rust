array A1 = [2] F64 default [0.0, -0.0]
array A2 = [2] F64 default [-0.0, 0.0]
array A3 = [2] F64 default [1e400 - 1e400, 1e400 - 1e400]
array A4 = [2] F32 default [0.1, 0.1 + 0.0]
array A5 = [2] F32 default [1, 1.0]
array A6 = [2] F64 default [1e400, 1e400]
array A7 = [2] F64 default [-1e400, 1e400]
array A8 = [3] A1 default [[0.0,-0.0],[0.0,-0.0],[0.0,-0.0]]
array A9 = [3] A1 default [[0.0,0.0],[0.0,-0.0],[0.0,0.0]]
array B1 = [2] A5
array B2 = [2] A5 default 1
array B3 = [2] A5 default [1, [1, 1]]
enum E { X, Y } default Y
array B4 = [2] E
array B5 = [2] E default E.Y
array B6 = [2] E default [E.Y, E.Y]
array B7 = [2] E default E.X
struct S { e: E, a: A5 }
array B8 = [2] S
array C2 = [2] S default [ { }, { a = [1, 1] } ]
type TS = S
array C4 = [1] string default "abc"
array C5 = [2] string size 2 default ""
array C6 = [2] bool default false
array C7 = [2] bool default [false, true]
array C8 = [2] U8 default 0
array C9 = [2] U8 default [0, 0x0]
array D1 = [2] I8 default -0
array D2 = [2] F32 default -0.0
array D3 = [2] F64 default 0
array D4 = [2] C4
array D5 = [2] C4 default "abc"
array D6 = [2] C4 default ["abc"]
struct S2 { x: U32, y: F32 } default { y = 0 }
array D7 = [2] S2 default { x = 0, y = 0.0 }
array D8 = [2] S2 default { x = 0 }
array D9 = [2] S2 default { }
array E1 = [2] S2
