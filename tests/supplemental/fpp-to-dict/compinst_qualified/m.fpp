module Comps {
  passive component A {}
  module Inner {
    passive component A {}
  }
}
passive component A {}
module M {
  instance a: Comps.A base id 0x100
  module N {
    instance a: Comps.Inner.A base id 0x200
    instance top: A base id 0x250
  }
  deployment topology D {
    instance a
    instance N.a
    instance M.N.top
    instance outer
  }
}
instance outer: A base id 0x300
module M {
  module N {
    @ Reopened module, component found by a relative name
    instance rel: Inner.A base id 0x50
  }
  module Inner {
    passive component A {}
  }
}
deployment topology E {
  instance M.N.rel
  instance M.a
}
