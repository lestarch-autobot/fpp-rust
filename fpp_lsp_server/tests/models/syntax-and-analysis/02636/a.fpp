module R0 {
array Q = [] U32
}
module R2 {
state machine M { signal s
 initial enter C
 choice C { if g enter C else enter C }
 guard g }
}
