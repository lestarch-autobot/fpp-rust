struct S {
  mf_x: string
  mBBAa: U8
  mq: U32
  mc: string
  malpha: bool
  mEcho9: U8
  mv: F32
  mSs: A
  mpp: U8
  myy: bool
  mXx: E
  mLL: E
}
struct S2 { x: S, y: [2] E, z: string size 7 } default { z = "q" }
dictionary constant KAaAa = "s0"
dictionary constant KEEe = 4
dictionary constant KAaBB = 5
dictionary constant Kuu = true
dictionary enum DE { X, Y }
dictionary array DA = [2] DS
dictionary type DT = DA
state machine M {
  action a
  guard g
  signal sigz
  signal siggg
  signal sigAaAa
  signal sigpp
  signal sigf_x
  signal sigDq
  signal sigt1
  signal sigv
  signal sigBB
  signal sigoO
  signal sigAa
  signal sigmm
  initial enter Stt1
  choice ChEcho9 { if g enter Stv else enter StXx }
  choice ChDq { if g enter StDq else enter Stff }
  choice ChBB { if g enter Stn else enter StSs }
  choice ChAaBB { if g enter Stpp else enter Stpp }
  choice Cht1 { if g enter Stff else enter Styy }
  choice Chww { if g enter Stt1 else enter Stt1 }
  state Stt1 {
    on siggg do { a } enter StXx
    on sigf_x do { a } enter ChEcho9
    on sigoO do { a } enter StBravo
    on sigDq do { a } enter ChDq
    on sigpp do { a } enter ChDq
    on sigAaAa do { a } enter ChAaBB
    on sigAa do { a } enter StBravo
    on sigv do { a } enter ChAaBB
    on sigt1 do { a } enter ChAaBB
    on sigBB do { a } enter ChAaBB
  }
  state StXx {
    on sigmm do { a } enter Styy
    on sigt1 do { a } enter ChDq
    on sigv do { a } enter ChBB
    on sigf_x do { a } enter Stn
  }
  state Styy {
    on sigAa do { a } enter StDq
    on sigAaAa do { a } enter ChBB
    on sigoO do { a } enter ChEcho9
    on sigt1 do { a } enter ChAaBB
    on sigf_x do { a } enter StEcho9
    on sigmm do { a } enter Stf_x
    on sigDq do { a } enter Chww
  }
  state StDq {
    on sigoO do { a } enter StSs
    on sigv do { a } enter ChAaBB
  }
  state StSs {
    on sigAaAa do { a } enter StEcho9
    on sigz do { a } enter Cht1
  }
  state StEcho9 {
    on sigoO do { a } enter Stv
    on siggg do { a } enter Chww
    on sigDq do { a } enter Stt1
    on sigmm do { a } enter ChDq
    on sigv do { a } enter Cht1
    on sigt1 do { a } enter ChAaBB
    on sigf_x do { a } enter Styy
    on sigz do { a } enter ChAaBB
    on sigAa do { a } enter Stpp
    on sigBB do { a } enter StDq
    on sigpp do { a } enter Stff
  }
  state Stv {
    on sigAaAa do { a } enter Stpp
    on sigAa do { a } enter ChEcho9
    on sigpp do { a } enter StDq
    on sigDq do { a } enter StDq
    on sigmm do { a } enter StXx
    on sigz do { a } enter ChAaBB
    on sigBB do { a } enter ChBB
  }
  state Stpp {
    on sigAa do { a } enter StBravo
    on sigz do { a } enter ChDq
    on sigBB do { a } enter StSs
  }
  state StBravo {
    on siggg do { a } enter Stf_x
    on sigAaAa do { a } enter ChBB
    on sigoO do { a } enter ChAaBB
    on sigf_x do { a } enter ChBB
    on sigv do { a } enter ChBB
    on sigpp do { a } enter Chww
    on sigDq do { a } enter StBravo
    on sigz do { a } enter ChAaBB
    on sigmm do { a } enter Styy
    on sigBB do { a } enter Stf_x
    on sigt1 do { a } enter Stff
  }
  state Stf_x {
    on sigDq do { a } enter Stn
    on sigz do { a } enter ChAaBB
    on siggg do { a } enter StBravo
    on sigBB do { a } enter ChAaBB
    on sigf_x do { a } enter ChDq
    on sigAaAa do { a } enter ChBB
  }
  state Stn {
    on sigz do { a } enter Stff
    on siggg do { a } enter Cht1
    on sigpp do { a } enter Stn
    on sigoO do { a } enter Stff
    on sigmm do { a } enter StXx
    on sigDq do { a } enter StXx
    on sigAa do { a } enter Stv
  }
  state Stff {
    on sigDq do { a } enter Stt1
    on siggg do { a } enter Chww
    on sigAaAa do { a } enter ChAaBB
    on sigAa do { a } enter Styy
    on sigt1 do { a } enter StSs
    on sigf_x do { a } enter Styy
    on sigBB do { a } enter Stff
    on sigpp do { a } enter Cht1
  }
}
instance instdd: C base id 7000 queue size 10 stack size 100 priority 1
instance instEEe: C base id 11000 queue size 10 stack size 100 priority 1
topology Sub0 {
  include "inc_34_0.fppi"
  include "inc_34_1.fppi"
  include "inc_34_2.fppi"
}
topology Sub2 {
  instance instgg
  instance instt1
  instance instiI
}
topology Sub3 {
  instance instt1
  instance instEEe
  instance instXx
  instance instdd
}
deployment topology T {
  include "inc_38_0.fppi"
  include "inc_38_1.fppi"
  include "inc_38_2.fppi"
}
