module Fw { port Log
 port LogText
 port Time
 port Tlm }
enum E { A }
passive component C { event port eo
 text event port to
 time get port ti
 event Ev severity activity high format "x" throttle 3 every { seconds = 1, useconds = 1000000 } }
