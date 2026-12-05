passive component C {
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  event E1(a: U8, b: string) severity activity high id 5 format "{} {}" throttle 3
  event E2 severity warning low format "x"
  event E3 severity fatal id 5 format "y"
}
