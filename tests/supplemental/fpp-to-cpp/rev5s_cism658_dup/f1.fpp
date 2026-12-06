type T63 = E24
struct S30 { m31: E24, m863693: string, m33: E24, m34: U16, m35: F64, m36: E24 }
state machine SM105 {
  signal s108: T67
  guard g117
  signal tick
  choice Ch126 { if g117 enter St120 else enter St125 }
  state St120 {
    on tick enter St125
  }
  state St125 {
    on tick enter Ch126
  }
  initial enter St120
}
