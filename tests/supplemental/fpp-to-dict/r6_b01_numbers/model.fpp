
dictionary constant F0 = 0.0
dictionary constant F1 = -0.0
dictionary constant F2 = 4.9e-324
dictionary constant F3 = 2.2250738585072014e-308
dictionary constant F4 = 1.7976931348623157e308
dictionary constant F5 = 1e23
dictionary constant F6 = 9007199254740993.0
dictionary constant F7 = 0.1 + 0.2
dictionary constant F8 = 1e21
dictionary constant F9 = 1e-7
dictionary constant F10 = 123456789012345680000.0
dictionary constant F11 = 1e7
dictionary constant F12 = 9999999.999999998
dictionary constant F13 = 0.001
dictionary constant F14 = 0.0009999
dictionary constant F15 = 1.0E-3
dictionary constant F16 = 2e-323
dictionary constant F17 = 1e-400
dictionary constant F18 = 5e-324 / 2
dictionary constant F19 = 100.0 / 3
dictionary constant F20 = -1.0 / 3.0
dictionary constant F21 = 1e16
dictionary constant F22 = 1.0e-5
dictionary constant F23 = .5
dictionary constant F24 = 5.
dictionary constant F25 = 4.35
dictionary constant F26 = 2.9802322387695312E-8
dictionary constant F27 = 8.41E21
dictionary constant F28 = 2.0E-3
dictionary constant F29 = 1.0E23
dictionary constant I0 = 0x7FFFFFFFFFFFFFFF
dictionary constant I1 = 0xFFFFFFFFFFFFFFFF + 1
dictionary constant I2 = -9223372036854775809
dictionary constant I3 = 1267650600228229401496703205376 * 1267650600228229401496703205376
dictionary constant I4 = -0
dictionary constant I5 = 0x0
dictionary constant I6 = 7 / 2
dictionary constant I7 = -7 / 2
dictionary constant I8 = 1 - 2 * 3
dictionary constant I9 = 0xDEADbeef
dictionary constant B0 = true
dictionary constant B1 = false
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
telemetry X: U32
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
