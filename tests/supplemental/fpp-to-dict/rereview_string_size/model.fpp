enum E { A, B }
enum E2: U64 { A = 0xFFFFFFFFFFFFFFFE, B = 0xFFFFFFFFFFFFFFFF }
struct S { x: U32, y: F32, z: [2] U8, s: string size 4, e: E }
struct S2 { s: S, a: A2, t: T1 }
array A1 = [3] U8
array A2 = [2] A1
array AS = [2] S
array AStr = [2] string size 5
type T1 = U16
type T2 = T1
type T3 = S
type T4 = AS
type TS = string size 7
state machine SM
active component C {
  async input port schedIn: Svc.Sched
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut
  product request port productRequestOut
  async product recv port productRecvIn
  product send port productSendOut
param P: string size 3.5 default "x"
param Q: string size E.B default "y"
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
