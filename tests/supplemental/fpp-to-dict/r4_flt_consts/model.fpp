dictionary constant f0 = 1e999
dictionary constant f1 = -1e999
dictionary constant f2 = 1e999 - 1e999
dictionary constant f3 = 0.0
dictionary constant f4 = -0.0
dictionary constant f5 = 5e-324
dictionary constant f6 = 4.9e-324
dictionary constant f7 = 2.5e-324
dictionary constant f8 = 1e-400
dictionary constant f9 = 1.7976931348623157e308
dictionary constant f10 = 1.7976931348623159e308
dictionary constant f11 = 1e23
dictionary constant f12 = 9007199254740993.0
dictionary constant f13 = 0.1 + 0.2
dictionary constant f14 = 1e21
dictionary constant f15 = 1e-7
dictionary constant f16 = 123456789012345680000.0
dictionary constant f17 = 1.0e7
dictionary constant f18 = 9999999.999999998
dictionary constant f19 = 1e-3
dictionary constant f20 = 0.001
dictionary constant f21 = 1e7
dictionary constant f22 = 1.0E-5
dictionary constant f23 = 100.0
dictionary constant f24 = 4.35
dictionary constant f25 = 0.3
dictionary constant f26 = 2.2250738585072014e-308
dictionary constant f27 = 2.2250738585072011e-308
dictionary constant f28 = 1e22
dictionary constant f29 = 1e16
dictionary constant f30 = 123456.7
dictionary constant f31 = 1.0/3
dictionary constant f32 = 2.0*0.5
dictionary constant f33 = -(0.0)
dictionary constant f34 = 0.0*-1
dictionary constant f35 = 1e308*10
dictionary constant f36 = 3.4028235e38
dictionary constant f37 = 1.17549435e-38
dictionary constant f38 = 16777217.0
dictionary constant f39 = 0.1
dictionary constant f40 = 1e999 * 0.0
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
