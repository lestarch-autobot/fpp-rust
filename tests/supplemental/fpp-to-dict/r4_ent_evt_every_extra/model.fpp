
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

  event c severity fatal format "é" throttle 3 every { seconds = 1, useconds = 1, x = 2 }

}
instance c: C base id 0x100
deployment topology T {
  instance c

}
