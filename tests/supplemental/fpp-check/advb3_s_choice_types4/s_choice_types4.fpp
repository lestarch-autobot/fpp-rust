enum E { A }
enum F { A }
state machine M {
guard g
signal s: E
signal u: F
initial enter S
 state S {
on s enter C
on u enter C }
 choice C { if g enter S else enter S }
}
