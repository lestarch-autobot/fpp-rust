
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

  telemetry t: U8
  telemetry u: U8

}
instance c: C base id 0x100
deployment topology T {
  instance c
  telemetry packets P {
packet A group 0 { c.t }
 packet B id 7 group 1 { c.u }
 packet C group 2 { c.t }
 packet D id 3 group 1 { c.u }
 packet E group 2 { c.t }
  }
}
