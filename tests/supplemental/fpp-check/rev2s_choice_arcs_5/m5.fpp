state machine M {
  action a: U32
  guard g
  signal t
  signal s0: I16
  signal s1: bool
  signal s2: bool
  signal s3: I16
  signal s4: U32
  signal s5: U8
  signal s6: F64
  signal s7: U32
  initial enter S0
  choice J { if g do { a } enter S0 else enter S1 }
  state S5 { on s5 enter J; on t enter S6 }
  state S6 { on s6 enter J; on t enter S7 }
  state S4 { on s4 enter J; on t enter S5 }
  state S1 { on s1 enter J; on t enter S2 }
  state S3 { on s3 enter J; on t enter S4 }
  state S7 { on s7 enter J; on t enter S0 }
  state S0 { on s0 enter J; on t enter S1 }
  state S2 { on s2 enter J; on t enter S3 }
}
