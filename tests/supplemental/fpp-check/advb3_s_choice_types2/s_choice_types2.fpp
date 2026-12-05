state machine M {
action a: U32
guard g
signal s: U32
signal u
initial enter S
 state S {
on s enter C
on u enter C }
 choice C { if g do { a } enter S else enter S }
}
