module Fw { port Time
 port Tlm }
passive component C { time get port t
 telemetry port tlm
 telemetry X: U32 }
instance c: C base id 1
instance d: C base id 100
topology T { instance c
 telemetry packets P { packet A id 0 group 0 { c.X } } omit { d.X } }
