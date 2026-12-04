@ same JSON after map? two aliases to the same thing, reached via many paths
type T1 = U8
type T2 = T1
type T3 = T2
array A = [2] T3
array B = [2] A
struct S { a: A, b: B, t1: T1, t2: T2 }
passive component C {
    telemetry port tlmOut
    time get port timeGetOut
    telemetry X: S 
    telemetry Y: B 
    telemetry Z: T3 }
instance c: C base id 1
deployment topology Top { instance c }
