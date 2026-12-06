dictionary array A0 = [2] U8
dictionary array A1 = [2] A0
dictionary struct S1 { a: A1, s: [2] U8 }
dictionary type T1 = S1
dictionary array A2 = [2] A1
dictionary struct S2 { a: A2, s: [2] S1 }
dictionary type T2 = S2
dictionary array A3 = [2] A2
dictionary struct S3 { a: A3, s: [2] S2 }
dictionary type T3 = S3
dictionary array A4 = [2] A3
dictionary struct S4 { a: A4, s: [2] S3 }
dictionary type T4 = S4
dictionary array A5 = [2] A4
dictionary struct S5 { a: A5, s: [2] S4 }
dictionary type T5 = S5
dictionary array A6 = [2] A5
dictionary struct S6 { a: A6, s: [2] S5 }
dictionary type T6 = S6
dictionary array A7 = [2] A6
dictionary struct S7 { a: A7, s: [2] S6 }
dictionary type T7 = S7
dictionary array A8 = [2] A7
dictionary struct S8 { a: A8, s: [2] S7 }
dictionary type T8 = S8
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
