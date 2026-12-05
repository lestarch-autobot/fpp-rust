state machine SM162315 {
  signal s353780: bool
  signal s85: T537560
  signal s438641: S52
  signal s87: T13324
  signal s88: F32
  signal s89
  signal s90: U8
  action act91
  action act92
  action act93
  action act94
  action act95
  action act96
  guard g97
  guard g98
  signal tick
  choice Ch104 { if g97 enter St99 else enter St103 }
  state St99 {
    on tick enter St100
    on s88 enter St99
  }
  state St100 {
    on tick enter St101
    on s85 enter St100
    on s90 enter St99
  }
  state St101 {
    on tick enter St403535
    on s438641 enter St100
    on s85 enter St101
    on s353780 enter St99
    on s87 enter St103
    on s89 do { act92 } enter St99
  }
  state St403535 {
    on tick enter St103
    on s438641 enter St100
    on s89 if g98 enter St99
    on s353780 enter St99
  }
  state St103 {
    on tick enter Ch104
    on s353780 enter St99
    on s87 enter St103
    on s438641 enter St99
    on s85 enter St101
  }
  initial enter St99
}
port P80(a171340: E385595, ref a384003: bool)
instance i173: C127 base id 0x601000 queue size 10
instance i167: C127 base id 4096 queue size 10
array A58 = [6] F64
constant c3 = 47
struct S52 { m53: U64 }
