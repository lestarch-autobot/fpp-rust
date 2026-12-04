module Fw { port Log
 port LogText
 port Time }
passive component C { event E(a: U32) severity activity high format "{} {}"
 event port eventOut
 text event port textEventOut
 time get port timeGetOut }
