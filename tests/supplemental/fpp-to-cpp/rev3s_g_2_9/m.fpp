struct S {
  mdd: string
  mf_x: string
  mEEe: E
  mXx: F32
  mkilo: E
  mCc: U32
  mz: E
  mv: A
  mBB: F32
}
enum E { eBB = 0, ez = 1, eCc = 2, eXx = 3, eAaAa = 4, eq = 5, eiI = 6, eBBAa = 7, eBravo = 8 }
array A = [3] U16
struct S2 { x: S, y: [2] E, z: string size 7 } default { z = "q" }
dictionary constant KBravo = 0.0
dictionary constant KXx = 1
dictionary constant KBBBB = 3.0
dictionary constant Kuu = 4.5
dictionary constant Kyy = 6.0
dictionary constant Kn = 5
dictionary constant KAaAa = 9.0
dictionary constant KDq = true
dictionary constant Kq = 12.0
dictionary struct DS { diI: U8, dCc: U8, dEEe: U8, dXx: U8, dLL: U8, dAaAa: U8, doO: U8, dz: U8, dn: U8 }
dictionary enum DE { X, Y }
dictionary array DA = [2] DS
dictionary type DT = DA
constant CS = { sDq = 0, sXx = 1, sww = 2, sEEe = 3, sAaAa = 4, sf_x = 5, syy = 6, smm = 7, sff = 8 }
state machine M {
  action a
  guard g
  signal sigww
  signal sigBBBB
  signal sigEEe
  signal sigff
  signal sigDq
  signal sigpp
  signal sigv
  signal sigHk
  signal sigkilo
  initial enter StBBBB
  choice Chkilo { if g enter Strr else enter StAaAa }
  choice Chrr { if g enter StAaAa else enter StAaAa }
  choice ChAaBB { if g enter StAaAa else enter StEEe }
  choice Cht1 { if g enter Strr else enter StBBAa }
  state StBBBB {
    on sigkilo do { a } enter StDq
    on sigpp do { a } enter Chkilo
    on sigHk do { a } enter ChAaBB
    on sigDq do { a } enter StDq
    on sigww do { a } enter StBBBB
    on sigEEe do { a } enter Chkilo
    on sigff do { a } enter Chrr
    on sigv do { a } enter StBBBB
    on sigBBBB do { a } enter Strr
  }
  state StDq {
    on sigBBBB do { a } enter Stpp
    on sigEEe do { a } enter Chrr
    on sigv do { a } enter StBBAa
    on sigHk do { a } enter StBBBB
    on sigkilo do { a } enter StEEe
  }
  state Stpp {
    on sigww do { a } enter StBBAa
    on sigpp do { a } enter ChAaBB
  }
  state StBBAa {
    on sigEEe do { a } enter Strr
    on sigff do { a } enter Cht1
    on sigpp do { a } enter StBBBB
    on sigww do { a } enter StBBBB
    on sigv do { a } enter ChAaBB
    on sigDq do { a } enter StBBBB
    on sigHk do { a } enter Stff
  }
  state Strr {
    on sigEEe do { a } enter Stff
    on sigkilo do { a } enter Chkilo
    on sigpp do { a } enter StEEe
    on sigBBBB do { a } enter Chkilo
    on sigDq do { a } enter StBBBB
    on sigww do { a } enter Cht1
  }
  state Stff {
    on sigEEe do { a } enter StEEe
    on sigww do { a } enter Chrr
    on sigHk do { a } enter Chrr
    on sigkilo do { a } enter ChAaBB
    on sigDq do { a } enter ChAaBB
  }
  state StEEe {
    on sigDq do { a } enter Stq
    on sigpp do { a } enter ChAaBB
    on sigff do { a } enter StBBBB
  }
  state Stq {
    on sigHk do { a } enter StAaAa
    on sigww do { a } enter Cht1
    on sigEEe do { a } enter Stq
    on sigff do { a } enter StBBAa
    on sigDq do { a } enter StDq
    on sigBBBB do { a } enter Chrr
  }
  state StAaAa {
    on sigBBBB do { a } enter StBBBB
    on sigww do { a } enter Chkilo
    on sigff do { a } enter StAaAa
    on sigkilo do { a } enter Stff
    on sigDq do { a } enter Stpp
    on sigv do { a } enter Stff
    on sigpp do { a } enter Strr
  }
}
active component C {
  async input port pinq: [7] Ports.P
  async input port pinAa: [8] Ports.P
  async input port pinBravo: [8] Ports.P
  guarded input port piniI: [8] Ports.P
  sync input port pindd: [7] Ports.P
  guarded input port pinCc: [7] Ports.P
  sync input port pinDq: [8] Ports.P
  async input port pinEcho9: [6] Ports.P
  async input port pinf_x: [7] Ports.P
  output port poutkilo: [7] Ports.P
  output port poutgg: [6] Ports.P
  output port poutBBBB: [6] Ports.P
  output port poutoO: [8] Ports.P
  output port poutc: [8] Ports.P
  output port poutHk: [6] Ports.P
  output port poutAaBB: [6] Ports.P
  output port poutww: [6] Ports.P
  output port poutCc: [6] Ports.P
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
  guarded command CMDBBBB(a: U32) opcode 2
  sync command CMDff(a: S2) opcode 23
  async command CMDt1(a: S2) opcode 48
  guarded command CMDyy(a: S) opcode 14
  sync command CMDn(a: S2) opcode 6
  guarded command CMDv(a: E) opcode 13
  async command CMDEEe(a: string) opcode 1
  sync command CMDCc(a: A) opcode 33
  async command CMDgg(a: S2) opcode 42
  event EvHk(a: E) severity activity high id 2 format "{}"
  event EvXx(a: E) severity activity high id 23 format "{}"
  event EvSs(a: A) severity activity high id 48 format "{}"
  event EvEEe(a: E) severity activity high id 14 format "{}"
  event Evt1(a: U32) severity activity high id 6 format "{}"
  event Evalpha(a: E) severity activity high id 13 format "{}"
  event EvBB(a: A) severity activity high id 1 format "{}"
  event Evv(a: E) severity activity high id 33 format "{}"
  event Evn(a: A) severity activity high id 42 format "{}"
  telemetry TlBBAa: S id 2
  telemetry TlBBBB: E id 23
  telemetry Tln: U32 id 48
  telemetry TlEcho9: E id 14
  telemetry Tlalpha: S id 6
  telemetry Tlj0: S2 id 13
  telemetry Tlff: A id 1
  telemetry TlLL: U32 id 33
  telemetry TlAaBB: U32 id 42
  param PriI: A id 2 set opcode 204 save opcode 205
  param Prww: U32 id 23 set opcode 246 save opcode 247
  param Prz: E id 48 set opcode 296 save opcode 297
  param PrHk: S id 14 set opcode 228 save opcode 229
  param Prq: S id 6 set opcode 212 save opcode 213
  param Prdd: U32 id 13 set opcode 226 save opcode 227
  param PrAaBB: S id 1 set opcode 202 save opcode 203
  param Prc: U32 id 33 set opcode 266 save opcode 267
  param Prt1: A id 42 set opcode 284 save opcode 285
  product record Recww: U32 id 2
  product record RecBBBB: U32 id 23
  product record Recj0: A id 48
  product record RecXx: U32 id 14
  product record Recrr: E id 6
  product record Recpp: E id 13
  product record Recq: U32 id 1
  product record RecBB: A id 33
  product record RecAaBB: U32 id 42
  product container Conf_x id 2
  product container Congg id 23
  product container ConEcho9 id 48
  product container Conww id 14
  product container ConLL id 6
  product container Conrr id 13
  product container ConDq id 1
  product container Conz id 33
  product container Conn id 42
  state machine instance smiEcho9: M
  state machine instance smif_x: M
  state machine instance smic: M
  state machine instance smiiI: M
  state machine instance smiSs: M
  state machine instance smimm: M
  state machine instance smiHk: M
  state machine instance smiww: M
  state machine instance smiv: M
}
passive component Q {
  sync input port pinq: [6] Ports.P
  output port poutkilo: [6] Ports.P
  sync input port pinAa: [6] Ports.P
  output port poutgg: [6] Ports.P
  sync input port pinBravo: [6] Ports.P
  output port poutBBBB: [6] Ports.P
  sync input port piniI: [6] Ports.P
  output port poutoO: [6] Ports.P
  sync input port pindd: [6] Ports.P
  output port poutc: [6] Ports.P
  sync input port pinCc: [6] Ports.P
  output port poutHk: [6] Ports.P
  sync input port pinDq: [6] Ports.P
  output port poutAaBB: [6] Ports.P
  sync input port pinEcho9: [6] Ports.P
  output port poutww: [6] Ports.P
  sync input port pinf_x: [6] Ports.P
  output port poutCc: [6] Ports.P
}
instance instv: C base id 1000 queue size 10 stack size 100 priority 1
instance instAaAa: Q base id 2000
instance instLL: C base id 3000 queue size 10 stack size 100 priority 1
instance instSs: Q base id 4000
instance instHk: C base id 5000 queue size 10 stack size 100 priority 1
instance instEcho9: Q base id 6000
instance instrr: C base id 7000 queue size 10 stack size 100 priority 1
instance instyy: Q base id 8000
instance instn: C base id 9000 queue size 10 stack size 100 priority 1
topology Sub0 {
  instance instEcho9
  instance instSs
  instance instn
}
topology Sub1 {
  instance instLL
  instance instn
  instance instSs
  instance instEcho9
  instance instAaAa
  instance instrr
}
topology Sub2 {
  instance instLL
  instance instyy
  instance instSs
  instance instEcho9
  instance instv
  instance instrr
  instance instn
}
deployment topology T {
  import Sub0
  import Sub1
  import Sub2
  instance instv
  instance instAaAa
  instance instLL
  instance instSs
  instance instHk
  instance instEcho9
  instance instrr
  instance instyy
  instance instn
  connections GAaBB {
    instAaAa.poutCc -> instSs.piniI
    instrr.poutkilo -> instrr.pinCc
    instyy.poutww -> instn.pinBravo
  }
  connections Grr {
    instv.poutoO -> instrr.pinDq
  }
  connections Gz {
    instAaAa.poutCc -> instrr.piniI
    instHk.poutww -> instSs.pinBravo
  }
  connections Gq {
    instrr.poutc -> instyy.pinf_x
  }
  connections GAa {
    instyy.poutgg -> instSs.pinCc
    instv.poutCc -> instyy.pinAa
  }
  connections Gww {
    instEcho9.poutc -> instyy.pinf_x
    instyy.poutgg -> instv.pinCc
    instLL.poutc -> instrr.pinBravo
    instv.poutww -> instLL.pinDq
  }
  connections Guu {
    instHk.poutkilo -> instLL.pindd
    instn.poutkilo -> instyy.pinCc
    instv.poutAaBB -> instn.pinEcho9
    instSs.poutww -> instHk.pinBravo
  }
  connections Gpp {
    instn.poutgg -> instHk.pindd
    instEcho9.poutHk -> instHk.pindd
    instrr.poutgg -> instn.pinf_x
    instSs.poutCc -> instrr.pinBravo
  }
  connections GLL {
    instHk.poutoO -> instv.pinEcho9
  }
  telemetry packets P {
    packet Pkz id 74 group 0 { instv.TlBBAa, instLL.TlEcho9, instv.Tln, instn.Tln }
    packet Pkv id 88 group 1 { instn.TlBBAa, instHk.TlBBBB, instLL.TlLL, instrr.TlBBAa }
    packet Pkrr id 93 group 2 { instrr.Tln, instv.TlBBBB, instn.Tlj0, instrr.Tlalpha }
    packet PkCc id 41 group 0 { instHk.TlBBAa, instHk.TlLL, instn.TlAaBB }
  } omit { instn.Tlalpha, instrr.TlBBBB, instLL.TlBBBB, instv.TlAaBB, instv.Tlff, instrr.TlLL, instn.TlBBBB, instn.Tlff, instrr.Tlj0, instHk.TlAaBB, instLL.TlBBAa, instrr.TlEcho9, instLL.Tlff, instv.Tlj0, instLL.Tln, instn.TlLL, instHk.TlEcho9, instv.Tlalpha, instHk.Tlalpha, instHk.Tln, instLL.Tlalpha, instHk.Tlj0, instHk.Tlff, instn.TlEcho9, instv.TlLL, instv.TlEcho9, instLL.TlAaBB, instrr.Tlff, instLL.Tlj0, instrr.TlAaBB }
}
