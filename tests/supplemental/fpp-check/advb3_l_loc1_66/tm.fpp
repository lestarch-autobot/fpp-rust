module Fw { port Time port Tlm }
passive component TA {
  time get port t
  telemetry port tl
  telemetry X: U32
}
instance ta: TA base id 0x100
deployment topology TT {
  instance ta
  telemetry packets P { packet P1 group 1 { ta.X } }
  telemetry packets P2 { packet P1 group 1 { ta.X } }
}
topology TT2 { instance ta }
topology TT3 { instance ta }
topology TT4 { instance ta }
topology TT5 { instance ta }
passive component Unused { }
port UnusedP
constant unusedc = 1
type UnusedT
enum UnusedE { A }
state machine UnusedSM
interface UnusedI { }
module Empty { }
