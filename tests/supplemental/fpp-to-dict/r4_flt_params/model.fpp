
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

  param p3: F32 default 0.0
  param q3: F64 default 0.0
  param p4: F32 default -0.0
  param q4: F64 default -0.0
  param p5: F32 default 5e-324
  param q5: F64 default 5e-324
  param p6: F32 default 4.9e-324
  param q6: F64 default 4.9e-324
  param p7: F32 default 2.5e-324
  param q7: F64 default 2.5e-324
  param p8: F32 default 1e-400
  param q8: F64 default 1e-400
  param p9: F32 default 1.7976931348623157e308
  param q9: F64 default 1.7976931348623157e308
  param p10: F32 default 1.7976931348623159e308
  param q10: F64 default 1.7976931348623159e308
  param p11: F32 default 1e23
  param q11: F64 default 1e23
  param p12: F32 default 9007199254740993.0
  param q12: F64 default 9007199254740993.0
  param p13: F32 default 0.1 + 0.2
  param q13: F64 default 0.1 + 0.2
  param p14: F32 default 1e21
  param q14: F64 default 1e21
  param p15: F32 default 1e-7
  param q15: F64 default 1e-7
  param p16: F32 default 123456789012345680000.0
  param q16: F64 default 123456789012345680000.0
  param p17: F32 default 1.0e7
  param q17: F64 default 1.0e7
  param p19: F32 default 1e-3
  param q19: F64 default 1e-3
  param p20: F32 default 0.001
  param q20: F64 default 0.001
  param p21: F32 default 1e7
  param q21: F64 default 1e7
  param p22: F32 default 1.0E-5
  param q22: F64 default 1.0E-5
  param p23: F32 default 100.0
  param q23: F64 default 100.0
  param p24: F32 default 4.35
  param q24: F64 default 4.35
  param p25: F32 default 0.3
  param q25: F64 default 0.3
  param p26: F32 default 2.2250738585072014e-308
  param q26: F64 default 2.2250738585072014e-308
  param p27: F32 default 2.2250738585072011e-308
  param q27: F64 default 2.2250738585072011e-308
  param p28: F32 default 1e22
  param q28: F64 default 1e22
  param p29: F32 default 1e16
  param q29: F64 default 1e16
  param p30: F32 default 123456.7
  param q30: F64 default 123456.7
  param p31: F32 default 1.0/3
  param q31: F64 default 1.0/3
  param p32: F32 default 2.0*0.5
  param q32: F64 default 2.0*0.5
  param p33: F32 default -(0.0)
  param q33: F64 default -(0.0)
  param p34: F32 default 0.0*-1
  param q34: F64 default 0.0*-1
  param p36: F32 default 3.4028235e38
  param q36: F64 default 3.4028235e38
  param p37: F32 default 1.17549435e-38
  param q37: F64 default 1.17549435e-38
  param p38: F32 default 16777217.0
  param q38: F64 default 16777217.0
  param p39: F32 default 0.1
  param q39: F64 default 0.1
}
instance c: C base id 0x100
deployment topology T {
  instance c

}
