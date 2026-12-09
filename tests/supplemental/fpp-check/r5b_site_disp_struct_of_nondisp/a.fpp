module Fw { port Time
 port Log
 port LogText }
struct S { x: [2] T }
struct T { y: [3] S2 }
struct S2 { z: U32 }
passive component C { time get port t
 event port e
 text event port te
 event E(x: S) severity activity low format "{}" }
