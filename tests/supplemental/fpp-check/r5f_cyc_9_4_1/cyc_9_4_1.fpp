state machine S { initial enter C0
choice C0 { if g enter C2 else enter C1 }
choice C1 { if g enter C3 else enter C2 }
choice C2 { if g enter C4 else enter C3 }
choice C3 { if g enter C5 else enter C4 }
choice C4 { if g enter C6 else enter C5 }
choice C5 { if g enter C7 else enter C6 }
choice C6 { if g enter C8 else enter C7 }
choice C7 { if g enter C9 else enter C8 }
choice C8 { if g enter C9 else enter C9 }
guard g
state T
choice C9 { if g enter T else enter C4 }
}
