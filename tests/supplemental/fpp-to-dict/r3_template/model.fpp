port P
module template T(constant baseId: U32, type X, constant N: U8) {
  dictionary constant k = N
  dictionary type DT = X
  dictionary struct DS { a: [N] X }
  passive component C {
    telemetry Channel: X
    sync command DoIt(a: string size N)
    event Happened(x: X) severity activity high format "it happened {}"
    param p: X
    sync input port pIn: [N] P
    output port pOut: [N] P
    command reg port cmdRegOut
    command recv port cmdIn
    command resp port cmdResponseOut
    event port logOut
    text event port logTextOut
    telemetry port tlmOut
    time get port timeGetOut
    param get port prmGetOut
    param set port prmSetOut
  }
  instance c: C base id baseId
  instance d: C base id baseId + 0x1000
  topology Sub {
    instance c
    instance d
    connections G { c.pOut -> d.pIn
      d.pOut -> c.pIn }
  }
  topology Dep { import Sub
    connections H { c.pOut -> c.pIn } }
  module Inner { topology Dep2 { instance c } }
}
module A { expand T(constant 0x100, type U8, constant 2)
 deployment topology D { import Dep }
 system S: D
 deployment topology D2 { import Inner.Dep2 } }
module B { expand T(constant 0x10000, type F64, constant 3)
  deployment topology DB { import Dep
 import A.Sub }
  module template U(constant z: U32) { topology Never { instance c } }
}
