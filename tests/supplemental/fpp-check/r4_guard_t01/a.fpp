module Fw { port Log
 port LogText
 port Time
 port Tlm }
type T
passive component C { telemetry port t
 time get port ti
 telemetry X: T format "{}" }
