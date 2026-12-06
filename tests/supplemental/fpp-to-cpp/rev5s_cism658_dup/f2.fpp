state machine SM162315 {
  signal s85: T9
  guard g97
  signal tick
  choice Ch104 { if g97 enter St99 else enter St103 }
  state St99 {
    on tick enter St103
  }
  state St103 {
    on tick enter Ch104
  }
  initial enter St99
}
