dictionary array A = [3] U8 default 300
dictionary array B = [3] I8 default -200
dictionary array CC = [2] U64 default 18446744073709551616
dictionary array D=[2] U8 default -1
dictionary array E = [2] F32 default 16777217
dictionary array F = [2] F64 default 9007199254740993
dictionary array G = [2] F32 default 123456789012345678901234567890123456789012345678901234567890
dictionary array H = [2] I32 default 1e10
 dictionary array K = [2] I64 default 1e30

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
