state machine S { initial enter C0
choice C0 { if g enter C1 else enter C2 }
choice C1 { if g enter C2 else enter C3 }
choice C2 { if g enter C3 else enter C4 }
choice C3 { if g enter C4 else enter C5 }
choice C4 { if g enter C5 else enter C6 }
choice C5 { if g enter C6 else enter C6 }
guard g
state T
choice C6 { if g enter T else enter C0 }
}
