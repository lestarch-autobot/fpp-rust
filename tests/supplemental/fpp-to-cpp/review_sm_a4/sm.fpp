state machine Internal {
  signal s
  signal t: U32
  action a
  action b: U32
  guard g
  guard h: U32
  initial enter P
  state P {
    initial enter Q
    entry do { a }
    exit do { a }
    on s do { a }
    on t if h do { b }
    state Q {
      entry do { a, a }
      exit do { a, a }
      on s if g enter R2
      on t do { }
      initial enter R
      state R { exit do { a }; on t if h enter P; on s enter Z }
      state R2 { on t enter R; on s if g do { a } enter Q }
    }
    state Q2 { on s enter Q.R2; on t if h do { b, a, b } enter CH }
    choice CH { if h do { b } enter Q.R else do { a } enter CH2 }
    choice CH2 { if g enter Q2 else enter Q }
  }
  state Z { on t if h do { b } enter P.CH; on s enter P.Q2 }
}
