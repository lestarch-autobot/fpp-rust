dictionary constant i0 = 18446744073709551615
dictionary constant i1 = 18446744073709551616
dictionary constant i2 = -9223372036854775808
dictionary constant i3 = -9223372036854775809
dictionary constant i4 = 10000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
dictionary constant i5 = -10000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
dictionary constant i6 = 0xFFFFFFFFFFFFFFFFFFFFFFFF
dictionary constant i7 = -0
dictionary constant i8 = 0x0
dictionary constant i9 = 00012
dictionary constant i10 = 1 - 1
dictionary constant i11 = -(-5)
dictionary constant i12 = 7/2
dictionary constant i13 = -7/2
dictionary constant i14 = 7/-2
dictionary constant i15 = 1/1
dictionary constant i16 = 0xABCDEFabcdef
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
