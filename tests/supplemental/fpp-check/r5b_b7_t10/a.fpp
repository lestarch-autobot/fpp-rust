type FwSizeStoreType = U16
module template T(constant a: U32) { type S = string size a.x
 type S2 = string size a[0] }
module M { expand T(constant 1) }
