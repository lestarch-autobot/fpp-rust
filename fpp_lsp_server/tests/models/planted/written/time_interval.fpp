module Fw {
  port Time
  port Log
  port LogText
}
passive component C {
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  event E severity warning low format "x" throttle 1 \
    every { seconds = 1, useconds = 1, extra = 2 }
}
