state machine M {
guard g
signal s
initial enter S
state S {
on s enter A }
 choice A { if g enter S else enter B }
 choice B { if g enter S else enter C }
 choice C { if g enter S else enter A }
}
