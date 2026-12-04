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
module template T(instance i: I) {
 topology Top {
  instance i
 }
}
module M0 {
 expand T(instance c0)
}
module M3 {
 expand T(instance c3)
}
module M6 {
 expand T(instance c6)
}
module M2 {
 expand T(instance c2)
}
module M5 {
 expand T(instance c5)
}
module M4 {
 expand T(instance c4)
}
module M7 {
 expand T(instance c7)
}
module M1 {
 expand T(instance c1)
}
