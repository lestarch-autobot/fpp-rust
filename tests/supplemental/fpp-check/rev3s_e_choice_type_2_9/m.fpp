state machine M {
  guard g
  action a: U32
  signal s0: U32
  signal s1: bool
  signal s2: string
  signal s3: F32
  signal s4: U32
  signal s5: bool
  signal s6: string
  signal s7: F32
  signal s8: U32
  signal s9: bool
  signal s10: string
  signal s11: F32
  signal s12: U32
  signal s13: bool
  signal s14: string
  signal s15: F32
  signal s16: U32
  signal s17: bool
  state Init {
    on s13 enter JBBBB
    on s4 enter Jz
    on s3 enter JBB
    on s12 enter JBBBB
    on s15 enter JoO
    on s10 enter Jrr
    on s16 enter Jq
    on s9 enter JXx
    on s2 enter JBB
    on s17 enter Jq
    on s11 enter Jrr
    on s6 enter JCc
    on s14 enter JoO
    on s7 enter JCc
    on s5 enter Jz
    on s0 enter Jkilo
    on s1 enter Jkilo
    on s8 enter JXx
  }
  initial enter Init
  choice Jkilo { if g enter Init else enter Init }
  choice Jq { if g enter Init else enter Init }
  choice JCc { if g enter Init else enter Init }
  choice JBB { if g enter Init else enter Init }
  choice JBBBB { if g enter Init else enter Init }
  choice JoO { if g enter Init else enter Init }
  choice JXx { if g enter Init else enter Init }
  choice Jrr { if g enter Init else enter Init }
  choice Jz { if g enter Init else enter Init }
}
