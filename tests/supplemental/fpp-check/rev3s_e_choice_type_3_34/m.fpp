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
  signal s18: string
  signal s19: F32
  signal s20: U32
  signal s21: bool
  signal s22: string
  signal s23: F32
  signal s24: U32
  signal s25: bool
  signal s26: string
  signal s27: F32
  signal s28: U32
  signal s29: bool
  signal s30: string
  signal s31: F32
  signal s32: U32
  signal s33: bool
  signal s34: string
  signal s35: F32
  signal s36: U32
  signal s37: bool
  signal s38: string
  signal s39: F32
  signal s40: U32
  signal s41: bool
  signal s42: string
  signal s43: F32
  signal s44: U32
  signal s45: bool
  signal s46: string
  signal s47: F32
  signal s48: U32
  signal s49: bool
  signal s50: string
  signal s51: F32
  signal s52: U32
  signal s53: bool
  signal s54: string
  signal s55: F32
  signal s56: U32
  signal s57: bool
  signal s58: string
  signal s59: F32
  signal s60: U32
  signal s61: bool
  signal s62: string
  signal s63: F32
  signal s64: U32
  signal s65: bool
  signal s66: string
  signal s67: F32
  state Init {
    on s22 enter JLL
    on s53 enter JDq
    on s47 enter Jmm
    on s5 enter Jrr
    on s3 enter Jn
    on s42 enter Jt1
    on s57 enter Jv
    on s63 enter Jyy
    on s46 enter Jmm
    on s49 enter JAaAa
    on s7 enter JSs
    on s28 enter JEcho9
    on s31 enter Jalpha
    on s37 enter JCc
    on s59 enter JBBAa
    on s34 enter Jww
    on s11 enter Jc
    on s14 enter JBB
    on s26 enter JEEe
    on s1 enter Jgg
    on s65 enter JXx
    on s54 enter Jf_x
    on s58 enter JBBAa
    on s40 enter JBravo
    on s12 enter Jpp
    on s30 enter Jalpha
    on s10 enter Jc
    on s62 enter Jyy
    on s66 enter Jkilo
    on s64 enter JXx
    on s0 enter Jgg
    on s56 enter Jv
    on s36 enter JCc
    on s48 enter JAaAa
    on s60 enter JAa
    on s45 enter JoO
    on s19 enter JBBBB
    on s15 enter JBB
    on s27 enter JEEe
    on s17 enter Juu
    on s32 enter Jj0
    on s61 enter JAa
    on s6 enter JSs
    on s35 enter Jww
    on s43 enter Jt1
    on s38 enter Jdd
    on s41 enter JBravo
    on s50 enter Jff
    on s33 enter Jj0
    on s29 enter JEcho9
    on s51 enter Jff
    on s24 enter Jz
    on s8 enter JHk
    on s23 enter JLL
    on s20 enter JAaBB
    on s21 enter JAaBB
    on s55 enter Jf_x
    on s2 enter Jn
    on s44 enter JoO
    on s67 enter Jkilo
    on s16 enter Juu
    on s39 enter Jdd
    on s18 enter JBBBB
    on s52 enter JDq
    on s25 enter Jz
    on s4 enter Jrr
    on s13 enter Jpp
    on s9 enter JHk
  }
  initial enter Init
  choice JDq { if g enter Init else enter Init }
  choice Jv { if g enter Init else enter Init }
  choice Jt1 { if g enter Init else enter Init }
  choice JEcho9 { if g enter Init else enter Init }
  choice Jalpha { if g enter Init else enter Init }
  choice Jww { if g enter Init else enter Init }
  choice JXx { if g enter Init else enter Init }
  choice JEEe { if g enter Init else enter Init }
  choice JBravo { if g enter Init else enter Init }
  choice Jn { if g enter Init else enter Init }
  choice Jpp { if g enter Init else enter Init }
  choice JAa { if g enter Init else enter Init }
  choice Jrr { if g enter Init else enter Init }
  choice Jc { if g enter Init else enter Init }
  choice JoO { if g enter Init else enter Init }
  choice Jff { if g enter Init else enter Init }
  choice JBB { if g enter Init else enter Init }
  choice Jj0 { if g enter Init else enter Init }
  choice JBBAa { if g enter Init else enter Init }
  choice JHk { if g enter Init else enter Init }
  choice JCc { if g enter Init else enter Init }
  choice Jgg { if g enter Init else enter Init }
  choice JSs { if g enter Init else enter Init }
  choice Jz { if g enter Init else enter Init }
  choice JBBBB { if g enter Init else enter Init }
  choice Juu { if g enter Init else enter Init }
  choice Jdd { if g enter Init else enter Init }
  choice Jf_x { if g enter Init else enter Init }
  choice Jyy { if g enter Init else enter Init }
  choice JAaAa { if g enter Init else enter Init }
  choice JAaBB { if g enter Init else enter Init }
  choice Jkilo { if g enter Init else enter Init }
  choice Jmm { if g enter Init else enter Init }
  choice JLL { if g enter Init else enter Init }
}
