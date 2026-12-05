enum E { eHk = 0, eXx = 1, eAaBB = 2, epp = 3, eyy = 4 }
dictionary constant Kgg = true
dictionary constant Kalpha = "s3"
dictionary enum DE { X, Y }
dictionary array DA = [2] DS
dictionary type DT = DA
state machine M {
  action a
  guard g
  signal sigt1
  signal sigBravo
  signal sigXx
  signal sigAa
  signal sigkilo
  initial enter StEEe
  choice Chj0 { if g enter StEEe else enter StLL }
  choice Chq { if g enter StLL else enter Styy }
  state StEEe {
    on sigkilo do { a } enter Stn
    on sigXx do { a } enter Chj0
  }
  state Stn {
    on sigXx do { a } enter StLL
    on sigkilo do { a } enter Chq
  }
  state StLL {
    on sigAa do { a } enter Stmm
    on sigXx do { a } enter Chj0
    on sigt1 do { a } enter Stmm
    on sigBravo do { a } enter Chj0
  }
  state Stmm {
    on sigt1 do { a } enter Styy
    on sigXx do { a } enter Chq
    on sigkilo do { a } enter Chj0
  }
  state Styy {
    on sigAa do { a } enter StEEe
    on sigt1 do { a } enter Chj0
    on sigXx do { a } enter StLL
    on sigBravo do { a } enter Stmm
  }
}
active component C {
  include "inc_13_0.fppi"
  include "inc_13_1.fppi"
  include "inc_13_2.fppi"
}
instance instCc: C base id 1000 queue size 10 stack size 100 priority 1
instance instff: Q base id 2000
topology Sub0 {
  instance instXx
  instance instww
}
deployment topology T {
  include "inc_21_0.fppi"
  include "inc_21_1.fppi"
  include "inc_21_2.fppi"
}
