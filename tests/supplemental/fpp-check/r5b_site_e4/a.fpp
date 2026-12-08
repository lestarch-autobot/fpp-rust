passive component C {
  event port e
  time get port t
  text event port te
  event E severity activity low format "x" throttle 3 every { seconds = 5000000000 }
}
