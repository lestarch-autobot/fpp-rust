module M {
  struct D { x: U32 }
  state machine SM {
    action a1
    action a2: D
    guard g1
    guard g2: D
    signal s1
    signal s2: D
    signal s3
    initial do { a1 } enter C0
    choice C0 { if g1 do { a1, a1 } enter S1 else enter S2 }
    state S1 {
      entry do { a1 }
      exit do { a1 }
      initial enter S11
      state S11 {
        on s1 enter S12
        on s2 if g2 do { a2 } enter C1
      }
      state S12 { on s1 do { a1 } }
      choice C1 { if g2 do { a2 } enter S11 else do { a2 } enter S12 }
      on s3 enter S2
    }
    state S2 { on s1 enter S1  on s3 if g1 enter S2 }
  }
  state machine Ext
  active component C {
    state machine instance sm1: SM priority 2 drop
    state machine instance sm2: SM
    state machine instance e: Ext hook
  }
}
