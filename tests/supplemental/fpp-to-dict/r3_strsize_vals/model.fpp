enum E { A = 5, B = 7 }
constant F = 2.5
constant G = 3.0e0
constant H = 0x10
type T1 = string size E.A
type T2 = string size F
type T3 = string size G
type T4 = string size H + 1
type T5 = string size 1.9999999999999999
type T6 = string size 1e2
type T7 = string size 0.5 + 0.5
struct S { a: string size E.B, b: [2] string size F, c: T2, d: string size 2147483647 } default { a = "é" }
array Arr = [3] string size G default "\\ \" x"
active component C {
  include "comp_ports.inc"
  telemetry t1: T1
  telemetry t2: T2
  telemetry t3: T3
  telemetry t4: T4
  telemetry t5: T5
  telemetry t6: T6
  telemetry t7: T7
  telemetry t8: S
  telemetry t9: Arr
  telemetry t10: string size E.A
  sync command K(a: string size F, b: string size 4294967296.0)
  event Ev(a: string size G) severity fatal format "{}"
  param p: string size F default "ab"
  product record r: string size G
  product container k
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
