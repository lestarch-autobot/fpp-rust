struct S { x: U8, y: string } default { x = 1 }
struct S2 { x: U8, y: string } default { }
struct S3 { x: [2] U8, y: string } default { x = 3, y = "a" }
struct S4 { x: [2] U8, y: string } default { x = [3, 4], y = "a" }
