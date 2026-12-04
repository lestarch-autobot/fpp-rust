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
module template T(instance p3: I, instance p5: I, instance p2: I, instance p0: I, instance p6: I, instance p1: I, instance p7: I, instance p4: I) {
 topology Top {
  instance p3
  instance p5
  instance p2
  instance p0
  instance p6
  instance p1
  instance p7
  instance p4
 }
}
module M {
 expand T(instance c0, instance c1, instance c2, instance c3, instance c4, instance c5, instance c6, instance c7)
}
