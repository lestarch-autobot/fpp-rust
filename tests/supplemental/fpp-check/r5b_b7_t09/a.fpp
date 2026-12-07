type FwSizeStoreType = U16
module template T(type X) { type S = string size X }
module M { expand T(type U32) }
