module Fw { port Log
 port LogText
 port Time
 port Tlm }
struct S { a: string }
passive component C { telemetry port t
 time get port ti
 telemetry X: S format "{x}" }
