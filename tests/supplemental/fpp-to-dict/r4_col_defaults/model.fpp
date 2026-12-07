enum E { A, B }
dictionary struct S { a: U8, b: string, c: [3] E, d: bool, f: F32 }
 dictionary array AS = [2] S
 dictionary array AS2 = [2] S default [ { a = 1, b = "x", c = E.B, d = true, f = 0.1 }, { a = 2, b = "é", c = E.A, d = false, f = 1 } ]
 dictionary struct S2 { s: S, z: [2] AS2 } default { s = { a = 1, b = "q", c = E.B, d = true, f = 0.1 }, z = [ { a = 1, b = "x", c = E.B, d = true, f = 0.1 }, { a = 2, b = "é", c = E.A, d = false, f = 1 } ] }
 dictionary struct S3 { z: U8, a: U8, m: U8 } default { m = 1, a = 2, z = 3 }
 dictionary constant ev = E.B
 dictionary constant bv = true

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

  param p1: S2
  param p2: AS2 default [ { a = 9, b = "", c = E.B, d = true, f = -0.0 }, { a = 2, b = "é", c = E.A, d = false, f = 1e39 } ]
 param p3: S3 default { z = 255, a = 0, m = 7 }

}
instance c: C base id 0x100
deployment topology T {
 instance c

}
