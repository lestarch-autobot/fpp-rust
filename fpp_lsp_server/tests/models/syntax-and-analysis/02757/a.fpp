module R0 {
state machine M { signal s
 initial enter C
 choice C { if g enter C else enter C }
 guard g }
}
module R3 {
state machine M { initial enter S
 state S { on s enter T } }
}
