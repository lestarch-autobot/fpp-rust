signal s
action a
initial do { a } enter X
state X { on s if g do { a, a } enter X 
 state Y
 initial enter Y }
guard g
