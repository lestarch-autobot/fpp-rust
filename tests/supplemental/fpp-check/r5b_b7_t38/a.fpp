type FwSizeStoreType = U16
module template T(constant a: [2] U32) { constant c = a[0]
 type S = string size a[5]
 type S2 = string size a.x }
module M { expand T(constant [1, 2]) }
