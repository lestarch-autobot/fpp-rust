module K {
dictionary type T3 = U8
}
module M {
dictionary enum E6 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
module M {
instance i23: M.BBC21 base id 0x20000 queue size 10
}
module M {
instance i33: M.BBC21 base id 0xC0000 queue size 10
}
