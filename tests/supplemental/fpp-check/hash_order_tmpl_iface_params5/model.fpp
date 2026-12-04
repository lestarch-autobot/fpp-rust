port P
interface I {
    sync input port pIn: P
    output port pOut: P
}
passive component C {
    sync input port pIn: P
}

instance c0: C base id 256
instance c1: C base id 512
instance c2: C base id 768
instance c3: C base id 1024
instance c4: C base id 1280
module template T(instance p3: I, instance p1: I, instance p2: I, instance p0: I, instance p4: I) {
 topology Top {
  instance p3
  instance p1
  instance p2
  instance p0
  instance p4
 }
}
module M {
 expand T(instance c0, instance c1, instance c2, instance c3, instance c4)
}
