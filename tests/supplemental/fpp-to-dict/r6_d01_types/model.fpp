
module M {
  enum E: U8 { A = 1 @< a post
    @ b pre
    B = 0xFF, C = 3 } default C
  enum E2 { X, Y }
  enum E64: I64 { MIN = -9223372036854775808, MAX = 9223372036854775807 }
  enum EU64: U64 { MAX = 18446744073709551615 }
  type AL = E
  type AL2 = AL
  type AS = string size 3
  type ASD = string
  array AE = [2] AL2 default [E.A, E.B] format "{}"
  array AA = [2] AE
  array AStr = [2] string size 5 default ["a", "b"]
  array AStrD = [1] ASD
  array AB = [3] bool default true
  struct S {
    @ m1
    m1: U8 format "{x}" @< m1 post
    m2: [2] AL2
    m3: AA
    m4: string
    m5: AS
    m6: S2
    m7: [3] S2
    m8: F64 format "{.3f}"
    zz: bool
    Aa: U8
    BB: U8
  } default { m1 = 0xFF, m6 = { x = 5 } }
  struct S2 { x: I8, y: [2] E2 }
  array AS3 = [2] S
  type AAS = AS3
  struct Empty { }
  constant c = { a = 1, b = [1,2], c = "s", d = E.A, e = { f = 1.5 } }
}
dictionary constant DC = M.c
dictionary constant DC2 = [M.E.A, M.E.B]
dictionary constant DC3 = { x = [[1,2],[3,4]], y = { z = { w = "é" } } }
dictionary constant DC4 = M.E.A
dictionary constant DC5 = [1.0, 2, 3]
dictionary type DT = M.AAS
dictionary type DT2 = U32
dictionary array DA = [2] DT2
dictionary struct DS { a: DA, b: [1] M.Empty }
dictionary enum DE { A }
active component C {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut
  product get port productGetOut
  product request port productRequestOut
  async product recv port productRecvIn
  product send port productSendOut

  telemetry A: M.S
  telemetry B: M.AAS
  telemetry C: M.AStr
  telemetry D: M.AB
  telemetry E: M.E64
  telemetry F: M.EU64
  telemetry G: M.AStrD
  telemetry H: M.Empty
  param P: M.S default { m1 = 1, m2 = [M.E.A, M.E.B], m3 = [[M.E.A, M.E.B],[M.E.C, M.E.C]], m4 = "", m5 = "abc", m6 = { x = 1, y = M.E2.Y }, m7 = [{x=1,y=M.E2.X},{x=2,y=M.E2.X},{x=3,y=[M.E2.X,M.E2.Y]}], m8 = 1, zz = true, Aa = 1, BB = 2 }
  param Q: M.AS3
  param R: M.E default M.E.B
  param U: M.AA
  async command K(a: M.S, b: M.AL2, c: string, d: M.AS, e: M.ASD)
  event EV(a: M.E, b: M.AAS, c: string size 0x10) severity fatal format "{} {} {}"
  product record R1: M.S id 1
  product record R2: M.AE array id 2
  product container C1 id 3 default priority 10
  product container C2

}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
