struct S { x: U8, y: string }
array E = [2] S default { x = 1 }
array F = [2] S default [ { y = "a" }, { x = 3, y = "b" } ]
