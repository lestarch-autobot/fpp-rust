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
module template T(instance i: I) {
 topology Top {
  instance i
 }
}
module M4 {
 expand T(instance c4)
}
module M2 {
 expand T(instance c2)
}
module M3 {
 expand T(instance c3)
}
module M1 {
 expand T(instance c1)
}
module M0 {
 expand T(instance c0)
}
