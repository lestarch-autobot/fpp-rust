enum E { A = 2 }
constant c = 3
dictionary struct S { a: string size c }
dictionary type T = string size c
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

  telemetry t: string size c
  sync command k(a: string size c)
}
instance c: C base id 0x100
deployment topology T {
 instance c

}
