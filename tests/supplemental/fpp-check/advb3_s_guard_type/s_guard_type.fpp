state machine M {
guard g: bool
signal s: U8
initial enter S
state S {
on s if g enter S } }
