enum E: I8 { A = -128, B = 127 } default B
array A1 = [3] E
array A2 = [2] A1 default [[E.A,E.A,E.A],[E.B,E.A,E.B]]
array A3 = [2] string size 4 default ["é","b"] format "v={}"
array A4 = [1] F32 default [1.1]
array A5 = [2] F64 default [0.1, 1e-7]
struct S1 { a: A2, b: [3] U8, c: string, d: bool, e: F32, f: F64 } default { b = 7, e = 16777217.0, f = 0.1 }
struct S2 { s: S1, t: [2] S1 }
type TA = S2
type TB = TA
dictionary constant CE = E.A
dictionary constant CT = true
passive component C {
  telemetry port tlmOut
  time get port timeGetOut
  event port eventOut
  text event port textEventOut
  param get port prmGetOut
  param set port prmSetOut
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  telemetry T1: TB id 0x10 update on change format "{}"
  telemetry T8: F64 low { red -1, orange -2.5, yellow 3 } high { yellow 1e3, red 1e30 }
  telemetry T9: U8 low { yellow 3 } high { red 1, yellow 0 }
  telemetry T2: F32 high { red 0.1 }
  telemetry T3: U64 low { yellow 18446744073709551615 }
  telemetry T4: A3
  telemetry T5: string size 7 update always
  telemetry T6: I8 low { orange -128 } high { orange 127 }
  telemetry T7: F64 format "{.2e}" low { red -1e-320 }
  param P1: S1 default { a = [[E.A,E.B,E.A],[E.B,E.B,E.B]], b = 9, c = "é\"", d = true, e = 0.1, f = 1e22 } id 0x20 set opcode 0x80 save opcode 0x81
  param P2: F32 default 0.1
  param P3: F32 default 16777217
  param P4: string default "x"
  param P5: A5
  param P6: U8
  param P7: F64 default 1
  param P8: I64 default -9223372036854775808
  param P9: bool default false
  param P10: E default E.A
  param P11: A4 default [3]
  @ cmd
  sync command C1(a: TB, b: string size 3, c: A1 @< trailing
  ) opcode 0x5 
  guarded command C2
  event E1(a: S2, b: string) severity activity high id 3 format "{} {}" throttle 4
  event E2 severity warning low format "x"
  event E3(a: F32) severity fatal format "{.1f}" throttle 10 every {seconds=1,useconds=500000}
  event E4 severity diagnostic format "é \" \\ {{}}"
  event E5 severity command format ""
  event E6 severity activity low format ""
  event E7 severity warning high format "" throttle 1 every {seconds=4294967295}
}
active component D {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  async command A1 priority 3 drop
  async command A2 block
  async command A3(x: U8) priority 0x7FFFFFFF assert
  async command A4 hook
  async command A5
}
instance c: C base id 0x100
instance c2: C base id 0xFFFFFF00
instance d: D base id 0 queue size 10 stack size 1000 priority 1
deployment topology T { instance c
 instance c2
 instance d }
