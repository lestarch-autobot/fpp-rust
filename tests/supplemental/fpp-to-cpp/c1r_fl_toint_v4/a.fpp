array A1 = [3] U32 default [1.5, 0.5, 2.999]
array A2 = [3] U64 default [1e10, 1e19, 0.9]
array A3 = [3] I8 default [127.0, -127.2, 1e2]
array A4 = [2] I64 default [9.2e18, -9.2e18]
array A5 = [2] U8 default 254.9
array A6 = [2] I32 default [2147483647.0, -2147483648.0]
struct S { a: U8, b: I64, c: U16 } default { a = 1e2, b = 1e18, c = 0.9 }
array A7 = [2] U8 default [0.1 + 254, 255 * 1.0]
