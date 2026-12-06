enum E { A = 2 }
constant c = 3
dictionary struct S { a: string size E.A }
dictionary type T = string size E.A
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

  telemetry t: string size E.A
  sync command k(a: string size E.A)
}
instance c: C base id 0x100
deployment topology T {
 instance c

}
