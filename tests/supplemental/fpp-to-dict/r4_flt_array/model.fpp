dictionary array A = [5] F32 default [0.1, 1e39, 16777217.0, -0.0, 1e-46]
dictionary array B = [3] F64 default 0.1
dictionary struct S { x: F32, y: [2] F32, z: F64 } default { x = 0.1, y = 0.3, z = 0.1 }
dictionary array I = [2] U8 default 1.9
dictionary array J = [2] I8 default -1.9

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


}
instance c: C base id 0x100
deployment topology T {
  instance c

}
