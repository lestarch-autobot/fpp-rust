locate type T1 at "t1.fpp"
locate constant c1 at "c1.fpp"
locate port P1 at "missing1.fpp"
locate component K1 at "k1.fpp"
locate type T2 at "t2.fpp"
locate constant c2 at "c2.fpp"
locate port P2 at "missing2.fpp"
locate component K2 at "k2.fpp"
locate type T3 at "t3.fpp"
locate constant c3 at "c3.fpp"
locate port P3 at "missing3.fpp"
locate component K3 at "k3.fpp"
locate type T4 at "t4.fpp"
locate constant c4 at "c4.fpp"
locate port P4 at "missing4.fpp"
locate component K4 at "k4.fpp"
locate type T5 at "t5.fpp"
locate constant c5 at "c5.fpp"
locate port P5 at "missing5.fpp"
locate component K5 at "k5.fpp"
locate type T6 at "t6.fpp"
locate constant c6 at "c6.fpp"
locate port P6 at "missing6.fpp"
locate component K6 at "k6.fpp"
locate type T7 at "t7.fpp"
locate constant c7 at "c7.fpp"
locate port P7 at "missing7.fpp"
locate component K7 at "k7.fpp"
locate type T8 at "t8.fpp"
locate constant c8 at "c8.fpp"
locate port P8 at "missing8.fpp"
locate component K8 at "k8.fpp"
locate type T9 at "t9.fpp"
locate constant c9 at "c9.fpp"
locate port P9 at "missing9.fpp"
locate component K9 at "k9.fpp"
array A = [3] T1
struct S2 { x: T2, y: [c2] U32 }
struct S3 { x: T3, y: [c3] U32 }
struct S4 { x: T4, y: [c4] U32 }
struct S5 { x: T5, y: [c5] U32 }
struct S6 { x: T6, y: [c6] U32 }
struct S7 { x: T7, y: [c7] U32 }
struct S8 { x: T8, y: [c8] U32 }
struct S9 { x: T9, y: [c9] U32 }
passive component C {
 sync input port p1: P1
 sync input port p2: P2
 sync input port p3: P3
 sync input port p4: P4
 sync input port p5: P5
 sync input port p6: P6
 sync input port p7: P7
}
instance k1: K1 base id 1
instance k2: K2 base id 2
instance k3: K3 base id 3
instance k4: K4 base id 4
instance k5: K5 base id 5
instance k6: K6 base id 6
