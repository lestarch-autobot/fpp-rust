array A = [3] U16
struct S2 { x: S, y: [2] E, z: string size 7 } default { z = "q" }
dictionary constant Krr = 1
dictionary constant Kt1 = "s4"
dictionary enum DE { X, Y }
dictionary array DA = [2] DS
dictionary type DT = DA
state machine M {
  action a
  guard g
  signal sigrr
  signal sigDq
  signal sigAaBB
  signal sigv
  signal sigj0
  signal sigCc
  signal siggg
  signal sigc
  signal sign
  initial enter Stkilo
  choice Chmm { if g enter StBBAa else enter StBravo }
  choice ChAaAa { if g enter StBBAa else enter Stuu }
  choice Chrr { if g enter Stq else enter StBBAa }
  choice ChLL { if g enter StoO else enter Stkilo }
  state Stkilo {
    on sigj0 do { a } enter StoO
    on sigv do { a } enter Chmm
    on sigrr do { a } enter Stc
    on sigAaBB do { a } enter StEEe
    on sigDq do { a } enter Stkilo
  }
  state StoO {
    on sigCc do { a } enter Stt1
    on sigDq do { a } enter ChAaAa
  }
  state Stt1 {
    on sigCc do { a } enter Stq
    on sigrr do { a } enter Chrr
    on sigAaBB do { a } enter ChLL
    on siggg do { a } enter ChAaAa
    on sign do { a } enter StBravo
    on sigDq do { a } enter Chmm
  }
  state Stq {
    on sigj0 do { a } enter Stc
    on sigv do { a } enter ChLL
    on sigc do { a } enter Stc
  }
  state Stc {
    on sigj0 do { a } enter StBBAa
    on siggg do { a } enter Chmm
    on sign do { a } enter StBBAa
    on sigDq do { a } enter Chmm
  }
  state StBBAa {
    on sigCc do { a } enter StBravo
    on sigrr do { a } enter ChAaAa
  }
  state StBravo {
    on sigAaBB do { a } enter StEEe
    on sigCc do { a } enter Chrr
    on siggg do { a } enter Stq
    on sign do { a } enter StoO
    on sigc do { a } enter Stkilo
    on sigrr do { a } enter Stkilo
    on sigDq do { a } enter Stkilo
    on sigv do { a } enter Chrr
    on sigj0 do { a } enter Stt1
  }
  state StEEe {
    on sigrr do { a } enter Stuu
    on sigc do { a } enter ChLL
    on sigj0 do { a } enter StBBAa
    on sigDq do { a } enter Stkilo
  }
  state Stuu {
    on sign do { a } enter Stkilo
    on sigj0 do { a } enter Chmm
    on siggg do { a } enter StBravo
  }
}
active component C {
  include "inc_17_0.fppi"
  include "inc_17_1.fppi"
  include "inc_17_2.fppi"
}
instance instoO: Q base id 4000
