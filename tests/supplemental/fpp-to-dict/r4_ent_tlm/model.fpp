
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

  telemetry a: U8 update always
 telemetry b: U8 update on change
 telemetry c: F32 id 0x10 format "{}" low { red 1 } 
 telemetry d: string size 5
 telemetry e: I8 low { orange -3 } high { red -1, yellow 2, orange 1 }
 telemetry f: U8 low { red 300 }

}
instance c: C base id 0x100
deployment topology T {
  instance c

}
