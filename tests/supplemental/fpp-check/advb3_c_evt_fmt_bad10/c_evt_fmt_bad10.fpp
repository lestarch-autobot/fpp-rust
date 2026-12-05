type T = U8
passive component C {
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  event E1(a: T, b: bool) severity activity high format "{x} {d}"
}
