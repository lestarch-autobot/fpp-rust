port P
interface I {
    sync input port pIn: P
    output port pOut: P
}
passive component C {
    sync input port pIn: P
}
constant pad = [1,2]

instance c0: C base id 256
instance c1: C base id 512
instance c2: C base id 768
instance c3: C base id 1024
instance c4: C base id 1280
instance c5: C base id 1536
instance c6: C base id 1792
instance c7: C base id 2048
instance c8: C base id 2304
instance c9: C base id 2560
instance c10: C base id 2816
instance c11: C base id 3072
instance c12: C base id 3328
instance c13: C base id 3584
instance c14: C base id 3840
instance c15: C base id 4096
instance c16: C base id 4352
instance c17: C base id 4608
instance c18: C base id 4864
instance c19: C base id 5120
instance c20: C base id 5376
instance c21: C base id 5632
instance c22: C base id 5888
instance c23: C base id 6144
instance c24: C base id 6400
instance c25: C base id 6656
instance c26: C base id 6912
instance c27: C base id 7168
instance c28: C base id 7424
instance c29: C base id 7680
instance c30: C base id 7936
instance c31: C base id 8192
instance c32: C base id 8448
module template T(instance i: I) {
 topology Top {
  instance i
 }
}
module M10 {
 expand T(instance c10)
}
module M6 {
 expand T(instance c6)
}
module M8 {
 expand T(instance c8)
}
module M16 {
 expand T(instance c16)
}
module M19 {
 expand T(instance c19)
}
module M5 {
 expand T(instance c5)
}
module M20 {
 expand T(instance c20)
}
module M22 {
 expand T(instance c22)
}
module M4 {
 expand T(instance c4)
}
module M14 {
 expand T(instance c14)
}
module M13 {
 expand T(instance c13)
}
module M25 {
 expand T(instance c25)
}
module M3 {
 expand T(instance c3)
}
module M32 {
 expand T(instance c32)
}
module M28 {
 expand T(instance c28)
}
module M23 {
 expand T(instance c23)
}
module M7 {
 expand T(instance c7)
}
module M17 {
 expand T(instance c17)
}
module M9 {
 expand T(instance c9)
}
module M31 {
 expand T(instance c31)
}
module M2 {
 expand T(instance c2)
}
module M29 {
 expand T(instance c29)
}
module M0 {
 expand T(instance c0)
}
module M12 {
 expand T(instance c12)
}
module M30 {
 expand T(instance c30)
}
module M11 {
 expand T(instance c11)
}
module M26 {
 expand T(instance c26)
}
module M24 {
 expand T(instance c24)
}
module M18 {
 expand T(instance c18)
}
module M27 {
 expand T(instance c27)
}
module M21 {
 expand T(instance c21)
}
module M1 {
 expand T(instance c1)
}
module M15 {
 expand T(instance c15)
}
