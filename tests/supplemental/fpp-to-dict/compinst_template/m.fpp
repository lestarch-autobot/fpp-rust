passive component A {}
module template MT(constant baseId: U32, type T) {
  passive component Local {
    sync input port p: Ports.P
  }
  instance local: Local base id baseId
  instance outer: A base id baseId + 0x10
  module Deep {
    instance deep: Local base id baseId + 0x20
  }
  topology T {
    instance local
    instance outer
    instance Deep.deep
  }
}
expand MT(constant 0x1000, type U8)
module M {
  expand MT(constant 0x100, type U16)
  module N {
    expand MT(constant 0x10, type U32)
  }
}
deployment topology D {
  instance local
  instance M.local
  instance M.N.Deep.deep
  instance M.N.outer
}
deployment topology E {
  import T
  import M.T
  import M.N.T
}
