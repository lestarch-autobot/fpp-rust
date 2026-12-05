state machine M {
guard g
initial enter S
state S {
initial enter C
choice C { if g enter A else enter D }
choice D { if g enter A else enter T }
state A }
state T }
