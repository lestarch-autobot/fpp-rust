struct S3 { a: U32, b: U32, c: U32 } default { c = 1, a = 2 }
struct S4 { a: U32, b: string, c: F64, d: bool } default { d = true, b = "x" }
struct S5 { a: U32, b: string, c: F64, d: bool, e: [3] U8, f: U16 } default { f = 1, e = 3 }
struct S2 { z: [2] S3, a: S4 } default { a = { c = 1.5 } }
struct S1 { only: [1] U8 }
array AS = [2] S3 default [ { b = 7 }, { c = 9, a = 1 } ]
constant cs = { z = 1, y = 2, a = 3 }
active component C {
  include "comp_ports.inc"
  telemetry t3: S3
  telemetry t4: S4
  telemetry t5: S5
  telemetry t2: S2
  telemetry t1: S1
  telemetry ta: AS
  param p3: S3 default { b = 5, a = 1 }
  param p3b: S3 default { c = 5 }
  param p3c: S3
  param p5: S5 default { e = 9, a = 1 }
  param p2: S2 default { a = { d = false, a = 4 }, z = { c = 3 } }
  param pa: AS default [ { c = 1 }, { a = 1 } ]
  param pa2: AS
  product record r: U8
  product container k
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
