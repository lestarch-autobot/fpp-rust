passive component C {
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  event Ev severity activity high format "x" throttle 3 every { seconds = 1, useconds = 4294967297 }
}
