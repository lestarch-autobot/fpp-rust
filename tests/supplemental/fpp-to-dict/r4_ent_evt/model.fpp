
passive component C {

  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut

  event a severity activity high format "x" throttle 1
 event b(x: U8) severity warning low id 0x30 format "{}" throttle 2147483647
 event c severity fatal format "é" throttle 3 every { seconds = 1, useconds = 999999 }
 event d severity command format "a" throttle 2 every { seconds = 4294967295 }
 event e severity diagnostic format "" throttle 2 every {useconds=5}

}
instance c: C base id 0x100
deployment topology T {
  instance c

}
