module Fw { port Time; port Log; port LogText; port Tlm; port Cmd; port CmdReg; port CmdResponse; port PrmGet; port PrmSet }
passive component T {
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  event E0 severity activity high format "x" throttle 3 every { seconds = 1, useconds = 999999 }
  event E1(a: U8) severity warning low format "{}" throttle 1 every { useconds = 1 }
  event E2 severity fatal format "x" throttle 2 every { seconds = 4294967295 }
}
