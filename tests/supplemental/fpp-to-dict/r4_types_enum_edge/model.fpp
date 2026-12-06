dictionary enum E: I64 { A = -9223372036854775808, B = 9223372036854775807 } default B
 dictionary enum F: U64 { A = 18446744073709551615, B = 0 }
 dictionary enum G: U8 { A = 255 }
 dictionary enum H: I8 { A = -128, B = 127 }
 dictionary enum I { $enum, $type, Z }
 dictionary enum J: BaseIdType { A }
 type TT = I16
 type T2 = TT
 dictionary enum K: T2 { A = -1 }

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
