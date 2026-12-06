type A1 = U8
type A2 = A1
type A3 = A2
 dictionary array AR = [2] A3 default 7
 dictionary struct S { x: A3, y: [2] A2 }
 dictionary type A4 = A3
 constant k = 3
 dictionary constant kk = k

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

  telemetry t: A3
  sync command c(x: A2)
 param p: A3 default 250

}
instance c: C base id 0x100
deployment topology T {
  instance c

}
