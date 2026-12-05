state machine M {
action a: string
guard g
signal s: U32
signal u: string
initial enter S
 state S {
on s enter C
on u enter C }
 choice C { if g enter S else enter D }
 choice D { if g do { a } enter S else enter S }
}
