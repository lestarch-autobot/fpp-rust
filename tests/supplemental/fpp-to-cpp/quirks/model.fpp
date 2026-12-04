struct Inner { a: U8, b: U8 }
array Row = [2] U8
@ The format of an array whose elements are arrays
array Rows = [2] Row format "row {}"
@ The format of an array whose elements are structs
array Inners = [2] Inner format "inner {}"
@ A struct with a member that has the name of the struct
struct Named { Named: U32 format "{x} named", other: U32 format "{o}" }
@ A default value that sets a member of struct type
struct Outer { inner: Inner, rows: Rows, x: F32 } default { inner = { a = 1, b = 2 }, rows = [ [ 1, 2 ], [ 3, 4 ] ] }
