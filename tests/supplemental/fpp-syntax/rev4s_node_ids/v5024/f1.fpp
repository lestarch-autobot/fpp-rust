module M {
instance i53: AaC24 base id 0x1D0000 queue size 10 stack size 1024 priority 5
}
module M {
module N {
instance BBi35: AaC24 base id 0xB0000 queue size 10 stack size 1024 priority 5
}
}
instance i30: AaC24 base id 0x60000 queue size 10 stack size 1024 priority 5
port P17()
module M {
constant c11 = { m5 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m4 = "s", m1 = "s", m7 = "s", m3 = "s", m0 = true, m6 = "s", m2 = "s", m8 = 1 }
}
module M {
instance i37: AaC24 base id 0xD0000 queue size 10 stack size 1024 priority 5
}
module K {
instance i34: AaC24 base id 0xA0000 queue size 10 stack size 1024 priority 5
}
module M {
instance Aai46: AaC24 base id 0x160000 queue size 10 stack size 1024 priority 5
}
module K {
instance i40: AaC24 base id 0x100000 queue size 10 stack size 1024 priority 5
}
module K {
instance i38: AaC24 base id 0xE0000 queue size 10 stack size 1024 priority 5
}
instance BBi29: AaC24 base id 0x50000 queue size 10 stack size 1024 priority 5
module K {
instance Aai47: AaC24 base id 0x170000 queue size 10 stack size 1024 priority 5
}
instance i36: AaC24 base id 0xC0000 queue size 10 stack size 1024 priority 5
state machine SM21 {
  guard g0
  guard g1
  signal s0
  signal s1
  signal s2
  signal s3
  signal s4
  signal s5
  signal s6
  signal s7
  signal s8
  signal s9
  signal s10
  signal s11
  signal s12
  signal s13
  signal s14
  signal s15
  signal s16
  initial enter S0
  state S0 { on s7 enter S1
    on s1 enter S5
    on s0 enter S13
    on s3 enter S13
    on s5 enter S8 }
  state S1 { on s3 enter S2
    on s13 enter S1
    on s8 if g0 enter S0
    on s0 enter S12 }
  state S2 { on s2 enter S3
    on s12 if g0 enter S12
    on s7 enter S11
    on s4 if g0 enter S12 }
  state S3 { on s15 enter S4
    on s4 enter S16
    on s9 enter S4 }
  state S4 { on s16 enter S5 }
  state S5 { on s2 enter S6
    on s8 if g0 enter S11
    initial enter Sub5
    state Sub5 }
  state S6 { on s2 enter S7
    on s15 if g1 enter S14 }
  state S7 { on s9 enter S8
    on s0 enter S10
    on s10 enter S16
    on s11 enter S4
    on s7 enter S7
    on s13 enter S12 }
  state S8 { on s16 enter S9 }
  state S9 { on s4 enter S10
    on s1 enter S0 }
  state S10 { on s1 enter S11
    on s3 enter S11
    initial enter Sub10
    state Sub10 }
  state S11 { on s15 enter S12 }
  state S12 { on s4 enter S13
    on s15 enter S0
    on s16 if g0 enter S4
    initial enter Sub12
    state Sub12 }
  state S13 { on s6 enter S14
    on s16 enter S9 }
  state S14 { on s9 enter S15
    on s3 enter S14 }
  state S15 { on s7 enter S16
    on s4 enter S16
    on s10 enter S1 }
  state S16 { on s0 enter S0
    on s14 enter S15
    on s16 if g1 enter S3
    on s1 enter S2
    on s12 enter S16
    on s9 enter S8 }
}
module M {
dictionary type T14 = I16
}
deployment topology Top60 {
  instance M.i52
  instance i36
  instance i49
  instance M.i37
  instance M.i56
  instance K.i38
  instance M.i53
  instance K.i34
  instance i33
  import K.Top59
  connections G0 {

  }
  connections G1 {
    i36.po4 -> i36.pi2
    M.i56.po4[0] -> M.i56.pi2[0]
    i49.po4 -> M.i56.pi2
    M.i37.po4 -> M.i56.pi2
    M.i52.po4[0] -> i36.pi0
    i33.po4[0] -> i36.pi0[1]
    M.i53.po4[0] -> i49.pi2
  }
  connections G2 {

  }
  connections G3 {
    K.i38.po4 -> i36.pi2[0]
  }
  connections G4 {

  }
  connections G5 {
    K.i34.po4 -> M.i56.pi2[0]
  }
}
dictionary constant c13 = 1
module M {
instance Aai50: AaC24 base id 0x1A0000 queue size 10 stack size 1024 priority 5
}
module M {
instance i52: AaC24 base id 0x1C0000 queue size 10 stack size 1024 priority 5
}
instance i51: AaC24 base id 0x1B0000 queue size 10 stack size 1024 priority 5
module M {
constant c2 = 10
}
instance i42: AaC24 base id 0x120000 queue size 10 stack size 1024 priority 5
module K {
instance i25: AaC24 base id 0x10000 queue size 10 stack size 1024 priority 5
}
instance i27: AaC24 base id 0x30000 queue size 10 stack size 1024 priority 5
module M {
array BBA1 = [8] F32
}
module M {
instance i55: AaC24 base id 0x1F0000 queue size 10 stack size 1024 priority 5
}
module M {
port P18(a0: K.AaS8, a1: E9, a2: U32)
}
