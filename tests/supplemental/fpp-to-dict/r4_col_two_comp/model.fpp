enum E { A }
 enum Unused { A }
 struct S { e: E }
passive component C0 {

  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut

 telemetry t: S
 sync command c(e: E)
}
 instance c0a: C0 base id 0
 instance c0b: C0 base id 2048
passive component C1 {

  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut

 telemetry t: S
 sync command c(e: E)
}
 instance c1a: C1 base id 4096
 instance c1b: C1 base id 6144
passive component C2 {

  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut

 telemetry t: S
 sync command c(e: E)
}
 instance c2a: C2 base id 8192
 instance c2b: C2 base id 10240
passive component C3 {

  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut

 telemetry t: S
 sync command c(e: E)
}
 instance c3a: C3 base id 12288
 instance c3b: C3 base id 14336
passive component C4 {

  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut

 telemetry t: S
 sync command c(e: E)
}
 instance c4a: C4 base id 16384
 instance c4b: C4 base id 18432
passive component C5 {

  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut

 telemetry t: S
 sync command c(e: E)
}
 instance c5a: C5 base id 20480
 instance c5b: C5 base id 22528
deployment topology T {
 instance c0a
 instance c0b
 instance c1a
 instance c1b
 instance c2a
 instance c2b
 instance c3a
 instance c3b
 instance c4a
 instance c4b
 instance c5a
 instance c5b
}
deployment topology U { instance c3b
 instance c0a }
