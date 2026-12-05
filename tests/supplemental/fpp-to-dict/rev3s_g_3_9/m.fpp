struct S {
  mpp: U32
  mEEe: U8
  miI: bool
  mXx: string
  mAaBB: E
  muu: F32
  mSs: F32
  mc: A
  mt1: bool
}
enum E { eEEe = 0, eAaBB = 1, ez = 2, ej0 = 3, eoO = 4, euu = 5, eEcho9 = 6, eBB = 7, eq = 8 }
array A = [3] U16
struct S2 { x: S, y: [2] E, z: string size 7 } default { z = "q" }
dictionary constant Kyy = true
dictionary constant Kalpha = "s1"
dictionary constant KEcho9 = 2
dictionary constant Kkilo = "s3"
dictionary constant Kc = "s4"
dictionary constant Kj0 = "s5"
dictionary constant Kff = 6
dictionary constant KEEe = "s7"
dictionary constant KAa = 12.0
dictionary struct DS { dXx: U8, dgg: U8, dc: U8, diI: U8, dBBAa: U8, dEEe: U8, dCc: U8, dv: U8, dn: U8 }
dictionary enum DE { X, Y }
dictionary array DA = [2] DS
dictionary type DT = DA
constant CS = { st1 = 0, sAa = 1, sCc = 2, syy = 3, sww = 4, srr = 5, sSs = 6, sn = 7, sBBBB = 8 }
state machine M {
  action a
  guard g
  signal siggg
  signal sign
  signal sigrr
  signal sigSs
  signal sigHk
  signal sigc
  signal sigpp
  signal sigBB
  signal siguu
  initial enter StoO
  choice ChAaBB { if g enter StBB else enter StBravo }
  choice Chf_x { if g enter StoO else enter Stkilo }
  choice Chww { if g enter StBB else enter StBB }
  choice ChEcho9 { if g enter Stv else enter StoO }
  state StoO {
    on sigpp do { a } enter Stv
    on sigc do { a } enter ChAaBB
  }
  state Stv {
    on siguu do { a } enter StBravo
    on sigSs do { a } enter Chf_x
    on siggg do { a } enter Stv
    on sigrr do { a } enter ChAaBB
    on sigpp do { a } enter StCc
    on sigHk do { a } enter StoO
  }
  state StBravo {
    on sigpp do { a } enter Strr
    on sigHk do { a } enter Chww
    on sigBB do { a } enter Chww
    on sigrr do { a } enter StoO
    on sign do { a } enter Stww
  }
  state Strr {
    on sigc do { a } enter Stkilo
    on sigrr do { a } enter ChEcho9
    on sigpp do { a } enter StBB
    on sigSs do { a } enter Chf_x
    on siguu do { a } enter ChAaBB
    on sigHk do { a } enter Chf_x
    on sigBB do { a } enter StCc
  }
  state Stkilo {
    on siguu do { a } enter Stww
    on sigHk do { a } enter ChAaBB
    on sigSs do { a } enter Chf_x
  }
  state Stww {
    on sigHk do { a } enter StBB
    on sigpp do { a } enter Chf_x
    on sigrr do { a } enter StCc
    on siguu do { a } enter Stww
    on sigBB do { a } enter StoO
  }
  state StBB {
    on sigc do { a } enter StBBAa
    on siggg do { a } enter Chww
    on sigSs do { a } enter StBBAa
    on sigHk do { a } enter Stww
    on siguu do { a } enter Chf_x
    on sign do { a } enter Stww
    on sigBB do { a } enter ChAaBB
    on sigpp do { a } enter Chww
  }
  state StBBAa {
    on sigBB do { a } enter StCc
    on siggg do { a } enter ChEcho9
    on sigHk do { a } enter Stkilo
    on siguu do { a } enter Chf_x
    on sigc do { a } enter StBBAa
    on sigrr do { a } enter Stkilo
  }
  state StCc {
    on sigrr do { a } enter StoO
    on sigc do { a } enter ChAaBB
    on sign do { a } enter ChEcho9
    on siguu do { a } enter StBB
    on sigBB do { a } enter Stv
    on sigHk do { a } enter ChEcho9
    on sigpp do { a } enter StoO
  }
}
active component C {
  async input port piniI: [6] Ports.P
  sync input port pint1: [8] Ports.P
  guarded input port pinCc: [6] Ports.P
  guarded input port pinoO: [7] Ports.P
  sync input port pinrr: [6] Ports.P
  async input port pinHk: [6] Ports.P
  guarded input port pinkilo: [6] Ports.P
  sync input port pinf_x: [8] Ports.P
  async input port pinv: [7] Ports.P
  output port poutBB: [7] Ports.P
  output port poutgg: [8] Ports.P
  output port poutEEe: [6] Ports.P
  output port poutuu: [8] Ports.P
  output port poutv: [7] Ports.P
  output port poutBBAa: [8] Ports.P
  output port poutAa: [6] Ports.P
  output port poutHk: [7] Ports.P
  output port poutoO: [7] Ports.P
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
  guarded command CMDc(a: U32) opcode 34
  guarded command CMDAa(a: string) opcode 59
  async command CMDj0(a: S) opcode 22
  guarded command CMDmm(a: U32) opcode 40
  guarded command CMDalpha(a: string) opcode 26
  guarded command CMDpp(a: A) opcode 18
  guarded command CMDEEe(a: A) opcode 60
  async command CMDAaAa(a: S) opcode 36
  guarded command CMDt1(a: A) opcode 58
  event EvHk(a: U32) severity activity high id 34 format "{}"
  event Evpp(a: E) severity activity high id 59 format "{}"
  event Evc(a: E) severity activity high id 22 format "{}"
  event EvDq(a: A) severity activity high id 40 format "{}"
  event Evmm(a: U32) severity activity high id 26 format "{}"
  event EvAaAa(a: E) severity activity high id 18 format "{}"
  event EvAaBB(a: E) severity activity high id 60 format "{}"
  event EvBBBB(a: U32) severity activity high id 36 format "{}"
  event Evn(a: A) severity activity high id 58 format "{}"
  telemetry Tlpp: A id 34
  telemetry TlBravo: E id 59
  telemetry TlDq: A id 22
  telemetry TlAa: S2 id 40
  telemetry Tldd: U32 id 26
  telemetry TlAaBB: S id 18
  telemetry TlBBBB: A id 60
  telemetry Tlt1: E id 36
  telemetry TlBBAa: E id 58
  param PrHk: E id 34 set opcode 268 save opcode 269
  param PrEEe: S id 59 set opcode 318 save opcode 319
  param Prff: U32 id 22 set opcode 244 save opcode 245
  param Prkilo: U32 id 40 set opcode 280 save opcode 281
  param Prpp: S id 26 set opcode 252 save opcode 253
  param Prz: A id 18 set opcode 236 save opcode 237
  param PriI: E id 60 set opcode 320 save opcode 321
  param PrAaAa: A id 36 set opcode 272 save opcode 273
  param PrAaBB: U32 id 58 set opcode 316 save opcode 317
  product record Recdd: S id 34
  product record RecAaBB: S id 59
  product record Recuu: U32 id 22
  product record Recalpha: S id 40
  product record Recff: S id 26
  product record Recyy: U32 id 18
  product record RecEcho9: A id 60
  product record RecBravo: E id 36
  product record RecBBAa: A id 58
  product container ConEcho9 id 34
  product container Conww id 59
  product container Conyy id 22
  product container ConDq id 40
  product container Cont1 id 26
  product container ConLL id 18
  product container ConiI id 60
  product container Congg id 36
  product container Conkilo id 58
  state machine instance smiBB: M
  state machine instance smiHk: M
  state machine instance smiiI: M
  state machine instance smialpha: M
  state machine instance smiyy: M
  state machine instance smiz: M
  state machine instance smic: M
  state machine instance smiSs: M
  state machine instance smif_x: M
}
passive component Q {
  sync input port piniI: [6] Ports.P
  output port poutBB: [6] Ports.P
  sync input port pint1: [6] Ports.P
  output port poutgg: [6] Ports.P
  sync input port pinCc: [6] Ports.P
  output port poutEEe: [6] Ports.P
  sync input port pinoO: [6] Ports.P
  output port poutuu: [6] Ports.P
  sync input port pinrr: [6] Ports.P
  output port poutv: [6] Ports.P
  sync input port pinHk: [6] Ports.P
  output port poutBBAa: [6] Ports.P
  sync input port pinkilo: [6] Ports.P
  output port poutAa: [6] Ports.P
  sync input port pinf_x: [6] Ports.P
  output port poutHk: [6] Ports.P
  sync input port pinv: [6] Ports.P
  output port poutoO: [6] Ports.P
}
instance instc: C base id 1000 queue size 10 stack size 100 priority 1
instance instXx: Q base id 2000
instance instBBBB: C base id 3000 queue size 10 stack size 100 priority 1
instance instyy: Q base id 4000
instance instff: C base id 5000 queue size 10 stack size 100 priority 1
instance instt1: Q base id 6000
instance instAaAa: C base id 7000 queue size 10 stack size 100 priority 1
instance instn: Q base id 8000
instance instBravo: C base id 9000 queue size 10 stack size 100 priority 1
topology Sub0 {
  instance instn
  instance instt1
  instance instyy
  instance instBravo
  instance instAaAa
  instance instff
  instance instc
}
topology Sub1 {
  instance instyy
  instance instff
  instance instt1
  instance instn
  instance instc
}
topology Sub2 {
  instance instyy
  instance instAaAa
  instance instXx
  instance instc
  instance instBBBB
  instance instff
  instance instBravo
  instance instn
}
deployment topology T {
  import Sub0
  import Sub1
  import Sub2
  instance instc
  instance instXx
  instance instBBBB
  instance instyy
  instance instff
  instance instt1
  instance instAaAa
  instance instn
  instance instBravo
  connections GDq {
    instBBBB.poutAa -> instyy.piniI
    instBravo.poutgg -> instXx.pinkilo
    instBBBB.poutBBAa -> instc.pint1
    instc.poutHk -> instXx.pinrr
  }
  connections Gyy {
    instXx.poutoO -> instc.pinv
    instyy.poutoO -> instXx.pint1
    instBravo.poutoO -> instc.pinHk
  }
  connections Ggg {
    instXx.poutEEe -> instyy.pinoO
    instn.poutv -> instAaAa.pinHk
  }
  connections Guu {
    instt1.poutAa -> instBravo.pint1
    instAaAa.poutuu -> instBravo.pinkilo
    instBBBB.poutoO -> instAaAa.pinf_x
    instBBBB.poutEEe -> instAaAa.pinCc
  }
  connections Gff {
    instn.poutoO -> instn.pinf_x
  }
  connections Gz {
    instBBBB.poutuu -> instff.pinCc
    instBravo.poutuu -> instt1.pinv
  }
  connections GSs {
    instAaAa.poutuu -> instff.pinrr
    instc.poutHk -> instff.pinkilo
    instyy.poutBBAa -> instBBBB.pinoO
  }
  connections Gww {
    instn.poutAa -> instBBBB.pinf_x
    instyy.poutoO -> instn.piniI
    instn.poutAa -> instXx.piniI
  }
  connections Galpha {
    instyy.poutgg -> instyy.pinoO
    instff.poutuu -> instyy.pinrr
    instBBBB.poutBB -> instBBBB.pinrr
    instBBBB.poutBBAa -> instc.pinCc
  }
  telemetry packets P {
    packet Pkgg id 14 group 0 { instAaAa.TlBBBB, instff.TlBravo, instAaAa.Tldd, instAaAa.TlAaBB }
    packet Pkv id 85 group 1 { instBBBB.TlAaBB, instBravo.Tlpp, instff.TlBBBB, instff.Tlt1 }
    packet PkEEe id 63 group 2 { instBBBB.Tlpp, instBBBB.TlDq, instBravo.TlAa, instff.TlAaBB }
    packet PkDq id 65 group 0 { instAaAa.TlDq, instBravo.Tldd, instBravo.TlAaBB }
  } omit { instff.TlBBAa, instc.TlBBAa, instc.TlAa, instAaAa.TlAa, instBBBB.TlBBAa, instc.Tldd, instAaAa.TlBBAa, instBravo.TlBBAa, instBravo.TlDq, instff.TlDq, instc.TlBBBB, instBravo.TlBravo, instBBBB.TlBBBB, instBBBB.TlAa, instBBBB.Tldd, instBBBB.TlBravo, instAaAa.Tlt1, instc.TlBravo, instc.Tlpp, instff.TlAa, instAaAa.TlBravo, instff.Tldd, instc.TlDq, instff.Tlpp, instBBBB.Tlt1, instBravo.TlBBBB, instc.Tlt1, instBravo.Tlt1, instc.TlAaBB, instAaAa.Tlpp }
}
