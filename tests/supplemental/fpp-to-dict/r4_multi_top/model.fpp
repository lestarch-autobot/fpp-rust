dictionary constant a = 1
module M { enum E { A, B }
 struct S { e: E, a: [3] E } 
 array A3 = [3] E
 array AA = [2] S
 type T = AA
 passive component D {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut
 telemetry t: T
 event ev(x: S, y: string size 4, z: E) severity fatal format "{} {} {}"
 sync command cc(a: T, b: string, c: bool, d: F64)
 param pp: S default { e = E.B, a = [E.A, E.B, E.A] }
 }
 instance d: D base id 0x2000
 deployment topology T { instance d
 instance c }
 module TM { deployment topology T2 { instance M.d } }
 deployment topology U { import T
 import M.TM.T2 } }
 topology V { instance M.d }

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
