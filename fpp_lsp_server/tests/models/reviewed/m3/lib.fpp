module Lib {
  port P(v: U32)
  interface I {
    sync input port pIn: P
    output port pOut: P
  }
  passive component C {
    import I
  }
  constant shadow = 7
  type Ty = U16
  module template T(constant shadow: U32, type Ty, instance inst: I, constant n: U32) {
    constant twice = shadow * 2
    array Arr = [n] Ty
    struct St { a: Ty, b: Arr }
    enum E : Ty { A = shadow, B = 200 }
    constant viaE = E.A
    include "body.fppi"
    passive component Local {
      sync input port pIn: P
      output port pOut: P
      telemetry Chan: Arr
      time get port timeGetOut
      telemetry port tlmOut
    }
    instance local: Local base id shadow
    topology Top {
      instance inst
      instance local
      connections K {
        inst.pOut -> local.pIn
        local.pOut -> inst.pIn
      }
    }
  }
  module template Unused(constant q: U32) {
    constant uq = q + shadow
  }
}
