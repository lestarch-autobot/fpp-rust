# valid: matched ports to 8 peers each, automatic numbering
passive component C {
  output port o: [40] P
  sync input port i: [40] P
  match o with i
}
instance xAaAaAaAa: C base id 256
instance xAaAaAaBB: C base id 512
instance xAaAaBBAa: C base id 768
instance xAaAaBBBB: C base id 1024
instance xAaBBAaAa: C base id 1280
instance xAaBBAaBB: C base id 1536
instance xAaBBBBAa: C base id 1792
instance xAaBBBBBB: C base id 2048
instance xBBAaAaAa: C base id 2304
topology T {
  instance xAaAaAaAa
  instance xAaAaAaBB
  instance xAaAaBBAa
  instance xAaAaBBBB
  instance xAaBBAaAa
  instance xAaBBAaBB
  instance xAaBBBBAa
  instance xAaBBBBBB
  instance xBBAaAaAa
  connections G {
    xAaAaAaAa.o -> xBBAaAaAa.i
    xBBAaAaAa.o -> xAaAaAaAa.i
    xAaAaAaAa.o -> xAaBBBBBB.i
    xAaBBBBBB.o -> xAaAaAaAa.i
    xAaAaAaAa.o -> xAaBBBBAa.i
    xAaBBBBAa.o -> xAaAaAaAa.i
    xAaAaAaAa.o -> xAaBBAaBB.i
    xAaBBAaBB.o -> xAaAaAaAa.i
    xAaAaAaAa.o -> xAaBBAaAa.i
    xAaBBAaAa.o -> xAaAaAaAa.i
    xAaAaAaAa.o -> xAaAaBBBB.i
    xAaAaBBBB.o -> xAaAaAaAa.i
    xAaAaAaAa.o -> xAaAaBBAa.i
    xAaAaBBAa.o -> xAaAaAaAa.i
    xAaAaAaAa.o -> xAaAaAaBB.i
    xAaAaAaBB.o -> xAaAaAaAa.i
  }
}
