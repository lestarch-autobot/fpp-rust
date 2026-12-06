enum E { A, B }
 struct S { e: E, x: [2] E }
 array AR = [2] S
 type AL = AR
 type AL2 = AL
 dictionary type D1 = AL2
 dictionary struct D2 { a: AL, s: S, e: E }
 dictionary array D3 = [1] E
 dictionary enum E2 { A, B }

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

  sync command c1(a: E, b: S, c: AR, d: AL, e: AL2)
 event e1(a: E, b: S, c: AR, d: AL, e: AL2) severity fatal format "{}{}{}{}{}"
 telemetry t1: AL2
 telemetry t2: E
 param p1: S
 param p2: AL

}
instance c: C base id 0x100
deployment topology T {
 instance c

}
