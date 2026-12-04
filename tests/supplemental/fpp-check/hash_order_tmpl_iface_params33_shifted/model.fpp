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
module template T(instance p13: I, instance p0: I, instance p1: I, instance p29: I, instance p18: I, instance p7: I, instance p15: I, instance p22: I, instance p11: I, instance p12: I, instance p14: I, instance p6: I, instance p21: I, instance p8: I, instance p20: I, instance p9: I, instance p16: I, instance p24: I, instance p23: I, instance p25: I, instance p32: I, instance p3: I, instance p5: I, instance p10: I, instance p26: I, instance p31: I, instance p4: I, instance p19: I, instance p17: I, instance p2: I, instance p27: I, instance p28: I, instance p30: I) {
 topology Top {
  instance p13
  instance p0
  instance p1
  instance p29
  instance p18
  instance p7
  instance p15
  instance p22
  instance p11
  instance p12
  instance p14
  instance p6
  instance p21
  instance p8
  instance p20
  instance p9
  instance p16
  instance p24
  instance p23
  instance p25
  instance p32
  instance p3
  instance p5
  instance p10
  instance p26
  instance p31
  instance p4
  instance p19
  instance p17
  instance p2
  instance p27
  instance p28
  instance p30
 }
}
module M {
 expand T(instance c0, instance c1, instance c2, instance c3, instance c4, instance c5, instance c6, instance c7, instance c8, instance c9, instance c10, instance c11, instance c12, instance c13, instance c14, instance c15, instance c16, instance c17, instance c18, instance c19, instance c20, instance c21, instance c22, instance c23, instance c24, instance c25, instance c26, instance c27, instance c28, instance c29, instance c30, instance c31, instance c32)
}
