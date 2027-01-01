module Fw {
  port Log
  port LogText
  port Time
}
passive component C {
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  event E severity warning low format "x" throttle 1 every { seconds = 1e30, useconds = 1e30 }
}
instance c: C base id 0x100
