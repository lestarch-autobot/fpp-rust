constant a = [1, 2, 3]
constant b = a[1]
constant c = { x = 1, y = [ 1.5, 2.5 ], z = { w = "s" } }
constant d = c.x + c.y[1] + a[0]
constant e = c.z.w
constant f = [[1,2],[3,4]][1][0]
constant g = a[b - 1] + a[2 - 2]
enum E { A = a[2], B = c.x }
array AR = [a[2]] U8 default a
struct S { m: [c.x + 1] U8 } default { m = a[0] }
constant h = { x = E.A }.x
