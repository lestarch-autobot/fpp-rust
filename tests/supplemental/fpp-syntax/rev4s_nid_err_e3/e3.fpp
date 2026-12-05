state machine S { initial enter A state A { on s if g do { a, b } enter B on t do { x } } state B  choice C { if g do { a enter A else enter B } }
