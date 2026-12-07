module Fw { port Time
 port Tlm }
passive component C { time get port t
 telemetry port tlm
 telemetry X: U32 id -1 }
