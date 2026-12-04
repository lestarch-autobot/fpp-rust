state machine M {
  action a: U32
  guard g
  signal t
  signal s0: F64
  signal s1: I16
  signal s2: U32
  signal s3: bool
  initial enter S0
  choice J { if g do { a } enter S0 else enter S1 }
  state S3 { on s3 enter J; on t enter S0 }
  state S2 { on s2 enter J; on t enter S3 }
  state S1 { on s1 enter J; on t enter S2 }
  state S0 { on s0 enter J; on t enter S1 }
}
