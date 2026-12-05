enum En { A }
passive component C {
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  event E1(a: En) severity activity high format "{d}"
}
