module Fw { port Time
 port Log
 port LogText }
passive component C { time get port t
 event port e
 text event port te
 event E(x: F32) severity activity low format "{" }
