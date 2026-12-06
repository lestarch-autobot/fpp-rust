module Fw { port Log
 port LogText
 port Time
 port Tlm }
type T
type TT = T
passive component C { event port eo
 text event port to
 time get port ti
 event Ev(a: TT) severity activity high format "{}" }
