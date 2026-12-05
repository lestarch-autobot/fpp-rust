enum E { A }
array Ar = [3] U8
struct St { x: U8 }
state machine M {
action a: U32
action b: Ar
action c: St
signal s: E
signal t: U8
signal u: St
initial enter S
state S {
on s do { a }
on t do { b }
on u do { c } } }
