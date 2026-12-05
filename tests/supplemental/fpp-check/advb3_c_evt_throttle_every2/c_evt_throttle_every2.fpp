passive component C {
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  event E2 severity activity high format "x" throttle 3 every {seconds=1, x=2}
}
