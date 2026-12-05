passive component C {
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  event E2 severity activity high format "x" throttle 3 every {seconds=0,useconds=0}
}
