active component C {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut
  product get port productGetOut
  product request port productRequestOut
  async product recv port productRecvIn
  product send port productSendOut

  struct S { a: F32, b: F64, c: [3] F32, d: I64, e: U64 } default { a = 0.1, b = 0.1, c = 16777217.0, d = -9223372036854775808, e = 18446744073709551615 }
  array AF = [3] F32 default [0.1, 3.4028235e38, 1.401298464324817e-45]
  array AD = [2] F64 default [1e-320, 1.7976931348623157e308]
  telemetry X: S
  telemetry Y: AF
  telemetry Z: AD
  param P: F32 default 0.1
  param Q: F64 default 1e100
  param R: S default { a = 1e39, b = 1, c = [1,2,3], d = 0, e = 0 }
  telemetry W: F32 low { red -1e-3, orange 0.0, yellow 1 } high { yellow 2.5, orange 1e10, red 3.4e38 }

}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
