module A {
 enum E { X }; struct S { e: E }; array Arr = [2] S; type Abs; type Alias = Arr; type Alias2 = Alias; type AS = string size 4; type AU = U8; type AAbs = Abs
state machine Types {
  signal s1: A.E; signal s2: S; signal s3: Arr; signal s4: Abs; signal s5: Alias; signal s6: Alias2; signal s7: AS; signal s8: AU; signal s9: AAbs
  signal s10: string size 1; signal s11: F64; signal s12: I64; signal s13: I16; signal s14: U16; signal s15: I32
  action a1: A.E; action a2: S; action a3: Arr; action a4: Abs; action a5: Alias; action a6: Alias2; action a7: AS; action a8: AU; action a9: AAbs
  guard g1: A.E; guard g2: S; guard g3: Arr; guard g4: Abs; guard g5: Alias; guard g6: Alias2; guard g7: AS; guard g8: AU; guard g9: AAbs
  initial enter S
  state S {
  on s1 if g1 do { a1 } enter C1; on s2 if g2 do { a2 }; on s3 if g3 do { a3 }; on s4 if g4 do { a4 }; on s5 if g5 do { a5 } enter C5; on s6 if g6 do { a6 } enter C6
  on s7 if g7 do { a7 } enter C7; on s8 if g8 do { a8 }; on s9 if g9 do { a9 } enter C9; on s10 if g7 do { a7 } enter C7
  }
  choice C1 { if g1 do { a1 } enter S else enter S }
  choice C5 { if g5 do { a5 } enter S else do { a5 } enter S }
  choice C6 { if g6 do { a6 } enter S else do { a6 } enter S }
  choice C7 { if g7 do { a7 } enter S else enter S }
  choice C9 { if g9 do { a9 } enter S else enter S }
}}
