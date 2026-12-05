state machine M {
  guard g
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  signal s6
  signal s7
  signal s8
  state Init {
    on s0 enter Jkilo
    on s1 enter Jz
    on s2 enter JXx
    on s3 enter JBBBB
    on s4 enter Jq
    on s5 enter JBravo
    on s6 enter JLL
    on s7 enter Jff
    on s8 enter Jn
  }
  initial enter Init
  choice JAaAa { if g enter JLL else enter Init }
  choice JiI { if g enter Jq else enter Init }
  choice Jff { if g enter Init else enter Jmm }
  choice JBB { if g enter Jkilo else enter Init }
  choice JBBBB { if g enter Init else enter JoO }
  choice Jmm { if g enter Jff else enter Init }
  choice JXx { if g enter Init else enter Jrr }
  choice Jalpha { if g enter JBravo else enter Init }
  choice Jq { if g enter Init else enter JiI }
  choice JBravo { if g enter Init else enter Jalpha }
  choice JLL { if g enter Init else enter JAaAa }
  choice Jn { if g enter Init else enter JEEe }
  choice Jz { if g enter Init else enter JCc }
  choice Jkilo { if g enter Init else enter JBB }
  choice JCc { if g enter Jz else enter Init }
  choice JoO { if g enter JBBBB else enter Init }
  choice JEEe { if g enter Jn else enter Init }
  choice Jrr { if g enter JXx else enter Init }
}
