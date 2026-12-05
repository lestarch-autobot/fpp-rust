state machine M {
action a: F32
guard g: F64
signal s: U8
signal u: I8
signal v: F32
initial enter S
 state S {
on s enter C
on u enter C
on v enter C }
 choice C { if g do { a } enter S else enter S }
}
