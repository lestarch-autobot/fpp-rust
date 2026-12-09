module Fw { port Time
 port Log
 port LogText }
passive component C { time get port t
 event port e
 text event port te
 event E severity activity low format "x" throttle 1 every { seconds = 4294967296 } }
