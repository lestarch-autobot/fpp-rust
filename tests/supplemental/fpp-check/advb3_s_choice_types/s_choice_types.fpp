state machine M {
action a: U32
action b: U16
guard g
signal s: U32
signal t: U16
signal u
initial enter S
 state S {
on s enter C
on t enter C }
 choice C { if g do { b } enter S else do { a } enter S }
}
