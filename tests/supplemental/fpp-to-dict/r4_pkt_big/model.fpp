
array BIG = [1000] string size 60000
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

  telemetry t: BIG
 telemetry u: U8

}
instance c: C base id 0x100
deployment topology T {
  instance c
  telemetry packets P {
packet A id 1 group 0 { c.t
 c.u }
  }
}
