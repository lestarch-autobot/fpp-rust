module template Tp(constant bid: U32, type TT) {
  passive component C {
    telemetry port tlmOut
    time get port timeGetOut
    telemetry X: Arr }
  instance c: C base id bid
  array Arr = [2] TT
  dictionary constant K = bid
  deployment topology Top { instance c }
  module Inner { deployment topology InnerTop { instance c } }
}
module X1 { expand Tp(constant 0x100, type U8) }
module X2 { module Y { expand Tp(constant 0x200, type F32) } }
