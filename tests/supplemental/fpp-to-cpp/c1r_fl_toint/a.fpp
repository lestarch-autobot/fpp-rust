array A1 = [3] U32 default [1.5, -1.5, 2.999]
array A2 = [3] U64 default [1e10, 1e19, -1e19]
array A3 = [3] I8 default [300.7, -129.2, 1e400]
array A4 = [2] I64 default [9.3e18, -9.3e18]
array A5 = [2] U8 default 255.9
array A6 = [2] I32 default [2147483648.0, -2147483649.0]
struct S { a: U8, b: I64, c: U16 } default { a = 1e3, b = 1e30, c = -0.9 }
array A7 = [2] U8 default [0.1 + 255, 256 * 1.0]
