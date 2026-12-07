type Abs
 struct S { a: [2] Abs }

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

  sync command c(a: S)

}
instance c: C base id 0x100
deployment topology T {
  instance c

}
