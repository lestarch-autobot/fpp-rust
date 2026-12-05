type T = U32
type V = T
state machine M {
action a: T
signal s: V
signal t: U32
guard g
initial enter S
state S {
on s do { a } enter C
on t enter C }
choice C { if g do { a } enter S else enter S } }
