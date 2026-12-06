enum E { X, Y }
struct S { m: E }
constant a = [ { }, { q0 = {m = E.X} } ]
array A = [2] { q0: E } default [ { }, { q0 = E.X } ]
