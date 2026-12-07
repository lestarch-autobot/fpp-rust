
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

  param p0: F32 default 1e999
  param p1: F32 default -1e999
  param p2: F32 default 1e39
  param p3: F32 default 1e-46
  param p4: F32 default 3.4028236e38
  param p5: F32 default 1e999-1e999
}
instance c: C base id 0x100
deployment topology T {
  instance c

}
