state machine M {
guard g
action a: U8
initial enter C
state S
choice C { if g do { a } enter S else enter S } }
