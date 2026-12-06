module Fw { port Log
 port LogText
 port Time
 port Tlm }
type T
struct S { a: T }
array A = [2] S
passive component C { telemetry port t
 time get port ti
 telemetry X: A }
