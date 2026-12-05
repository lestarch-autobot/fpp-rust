passive component C {
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  event E2 severity activity high format "x" throttle 3 every {seconds=1, useconds=2}
  event E3 severity activity high format "x" throttle 3 every {seconds=1}
  event E4 severity activity high format "x" throttle 3 every {useconds=1}
}
