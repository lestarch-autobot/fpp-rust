type FwSizeStoreType = U16
module template T(constant a: string) { type S = string size a
 struct Z { s: S } }
module M { expand T(constant "x") }
