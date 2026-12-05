state machine M {
action a: U32
signal s: string
initial enter S
state S {
on s do { a } enter S } }
