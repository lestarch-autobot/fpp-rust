state machine M {
  action a: U32
  guard g
  signal t
  signal s0: F64
  signal s1: I16
  signal s2: I16
  signal s3: F64
  signal s4: bool
  signal s5: I16
  initial enter S0
  choice J { if g do { a } enter S0 else enter S1 }
  state S1 { on s1 enter J; on t enter S2 }
  state S5 { on s5 enter J; on t enter S0 }
  state S2 { on s2 enter J; on t enter S3 }
  state S0 { on s0 enter J; on t enter S1 }
  state S4 { on s4 enter J; on t enter S5 }
  state S3 { on s3 enter J; on t enter S4 }
}
