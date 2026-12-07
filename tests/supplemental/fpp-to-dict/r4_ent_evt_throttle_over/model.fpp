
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

  event a severity activity high format "x" throttle 4294967296

}
instance c: C base id 0x100
deployment topology T {
  instance c

}
