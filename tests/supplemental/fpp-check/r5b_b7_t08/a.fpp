type FwSizeStoreType = U16
module template T(constant a: bool) { type S = string size a
 array Z = [2] S }
module M { expand T(constant true) }
