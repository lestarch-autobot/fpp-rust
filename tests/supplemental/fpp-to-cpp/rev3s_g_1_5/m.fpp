struct S {
  miI: U8
  mEcho9: bool
  mq: bool
  mHk: A
  mBBAa: bool
}
enum E { en = 0, egg = 1, eBBAa = 2, eBravo = 3, eyy = 4 }
array A = [3] U16
struct S2 { x: S, y: [2] E, z: string size 7 } default { z = "q" }
dictionary constant KBB = 0
dictionary constant Kalpha = 1
dictionary constant KAaAa = true
dictionary constant Krr = 3
dictionary constant KoO = 4
dictionary struct DS { dBravo: U8, dEEe: U8, dalpha: U8, dyy: U8, dn: U8 }
dictionary enum DE { X, Y }
dictionary array DA = [2] DS
dictionary type DT = DA
constant CS = { sBB = 0, sBravo = 1, sDq = 2, soO = 3, sAaAa = 4 }
state machine M {
  action a
  guard g
  signal sigSs
  signal sigBravo
  signal sigAa
  signal sigff
  signal siggg
  initial enter StBBAa
  choice ChLL { if g enter StBBAa else enter StoO }
  choice ChSs { if g enter StBBBB else enter Stww }
  state StBBAa {
    on sigAa do { a } enter Stff
    on siggg do { a } enter ChLL
    on sigff do { a } enter Stww
  }
  state Stff {
    on siggg do { a } enter StoO
    on sigSs do { a } enter ChSs
    on sigBravo do { a } enter Stww
    on sigff do { a } enter ChLL
    on sigAa do { a } enter Stff
  }
  state StoO {
    on siggg do { a } enter Stww
    on sigAa do { a } enter ChLL
    on sigSs do { a } enter ChLL
    on sigBravo do { a } enter StBBBB
  }
  state Stww {
    on sigBravo do { a } enter StBBBB
    on sigff do { a } enter ChSs
  }
  state StBBBB {
    on sigff do { a } enter StBBAa
    on sigSs do { a } enter ChLL
    on sigBravo do { a } enter StoO
    on siggg do { a } enter ChLL
  }
}
active component C {
  guarded input port pinz: [7] Ports.P
  guarded input port pinkilo: [7] Ports.P
  sync input port pinCc: [7] Ports.P
  guarded input port pinoO: [8] Ports.P
  guarded input port pinalpha: [8] Ports.P
  output port poutmm: [6] Ports.P
  output port poutEEe: [7] Ports.P
  output port poutff: [8] Ports.P
  output port poutoO: [8] Ports.P
  output port poutz: [6] Ports.P
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  param get port prmGetOut
  param set port prmSetOut
  telemetry port tlmOut
  text event port textEventOut
  time get port timeGetOut
  product get port productGetOut
  product request port productRequestOut
  async product recv port productRecvIn
  product send port productSendOut
  sync command CMDAaBB(a: U32) opcode 33
  sync command CMDXx(a: U32) opcode 35
  sync command CMDff(a: S) opcode 13
  guarded command CMDmm(a: S2) opcode 27
  guarded command CMDCc(a: S2) opcode 3
  event Evv(a: U32) severity activity high id 33 format "{}"
  event EvBBBB(a: U32) severity activity high id 35 format "{}"
  event EvBravo(a: E) severity activity high id 13 format "{}"
  event EvoO(a: E) severity activity high id 27 format "{}"
  event EvLL(a: U32) severity activity high id 3 format "{}"
  telemetry Tlq: U32 id 33
  telemetry Tlc: S id 35
  telemetry TlEcho9: A id 13
  telemetry Tlf_x: E id 27
  telemetry TlBravo: A id 3
  param PrHk: E id 33 set opcode 266 save opcode 267
  param PrLL: E id 35 set opcode 270 save opcode 271
  param Prww: A id 13 set opcode 226 save opcode 227
  param PrSs: E id 27 set opcode 254 save opcode 255
  param PrEcho9: A id 3 set opcode 206 save opcode 207
  product record RecSs: S id 33
  product record RecBBBB: S id 35
  product record Recuu: A id 13
  product record RecBBAa: U32 id 27
  product record RecAaBB: A id 3
  product container ConAa id 33
  product container Conmm id 35
  product container Conq id 13
  product container Congg id 27
  product container ConCc id 3
  state machine instance smin: M
  state machine instance smiBB: M
  state machine instance smiBravo: M
  state machine instance smioO: M
  state machine instance smiz: M
}
passive component Q {
  sync input port pinz: [6] Ports.P
  output port poutmm: [6] Ports.P
  sync input port pinkilo: [6] Ports.P
  output port poutEEe: [6] Ports.P
  sync input port pinCc: [6] Ports.P
  output port poutff: [6] Ports.P
  sync input port pinoO: [6] Ports.P
  output port poutoO: [6] Ports.P
  sync input port pinalpha: [6] Ports.P
  output port poutz: [6] Ports.P
}
instance instj0: C base id 1000 queue size 10 stack size 100 priority 1
instance instc: Q base id 2000
instance instkilo: C base id 3000 queue size 10 stack size 100 priority 1
instance instAaAa: Q base id 4000
instance instCc: C base id 5000 queue size 10 stack size 100 priority 1
topology Sub0 {
  instance instCc
  instance instc
  instance instkilo
  instance instAaAa
  instance instj0
}
deployment topology T {
  import Sub0
  instance instj0
  instance instc
  instance instkilo
  instance instAaAa
  instance instCc
  connections Gz {
    instc.poutff -> instj0.pinz
    instj0.poutff -> instkilo.pinkilo
  }
  connections Guu {
    instCc.poutEEe -> instkilo.pinz
    instCc.poutz -> instj0.pinkilo
    instCc.poutEEe -> instAaAa.pinalpha
    instCc.poutoO -> instj0.pinkilo
  }
  connections GBB {
    instj0.poutz -> instc.pinoO
    instCc.poutoO -> instc.pinz
    instAaAa.poutz -> instkilo.pinoO
  }
  connections Gdd {
    instkilo.poutoO -> instCc.pinCc
  }
  connections Gt1 {
    instc.poutff -> instc.pinalpha
  }
  telemetry packets P {
    packet PkEcho9 id 10 group 0 { instkilo.Tlf_x, instCc.TlBravo, instkilo.TlEcho9 }
    packet Pkc id 17 group 1 { instj0.Tlq, instCc.Tlq }
  } omit { instCc.Tlf_x, instkilo.TlBravo, instCc.Tlc, instj0.Tlc, instj0.TlBravo, instj0.Tlf_x, instkilo.Tlc, instkilo.Tlq, instj0.TlEcho9, instCc.TlEcho9 }
}
