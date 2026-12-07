state machine S { initial enter C0
choice C0 { if g enter C2 else enter C1 }
choice C1 { if g enter C3 else enter C2 }
choice C2 { if g enter C3 else enter C3 }
guard g
state T
choice C3 { if g enter T else enter C3 }
}
