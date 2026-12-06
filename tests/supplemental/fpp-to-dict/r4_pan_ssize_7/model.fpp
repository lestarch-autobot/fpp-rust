enum E { A = 2 }
constant c = 3
dictionary struct S { a: string size 9223372036854775808 }
dictionary type T = string size 9223372036854775808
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

  telemetry t: string size 9223372036854775808
  sync command k(a: string size 9223372036854775808)
}
instance c: C base id 0x100
deployment topology T {
 instance c

}
