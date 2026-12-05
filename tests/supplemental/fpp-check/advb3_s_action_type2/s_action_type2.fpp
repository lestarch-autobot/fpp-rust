state machine M {
action a: U32
signal s
initial enter S
state S {
on s do { a } enter S } }
