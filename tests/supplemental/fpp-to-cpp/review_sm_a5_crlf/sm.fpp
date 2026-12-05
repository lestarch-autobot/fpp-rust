state machine NoSignals { action a; guard g; initial do { a } enter C; choice C { if g do { a } enter S else do { a } enter S }; state S { entry do { a } } }
state machine Semis { signal s; signal t; action a; initial enter S; state S { on s enter S; on t do { a, a }; entry do { a,
 a
} } }
state machine ManyStates {
  signal s
  initial enter S0
  state S0 { on s enter S1 }; state S1 { on s enter S2 }; state S2 { on s enter S3 }; state S3 { on s enter S4 }
  state S4 { on s enter S5 }; state S5 { on s enter S6 }; state S6 { on s enter S7 }; state S7 { on s enter S8 }
  state S8 { on s enter S9 }; state S9 { on s enter S10 }; state S10 { on s enter S11 }; state S11 { on s enter S0 }
}
