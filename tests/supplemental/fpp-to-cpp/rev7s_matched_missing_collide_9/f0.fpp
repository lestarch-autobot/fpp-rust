# match constraint with a missing connection on every instance
passive component C {
  output port o: [8] P
  sync input port i: [8] P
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
    xAaAaAaAa.o -> xAaAaAaBB.i
    xAaAaAaBB.o -> xAaAaBBAa.i
    xAaAaBBAa.o -> xAaAaBBBB.i
    xAaAaBBBB.o -> xAaBBAaAa.i
    xAaBBAaAa.o -> xAaBBAaBB.i
    xAaBBAaBB.o -> xAaBBBBAa.i
    xAaBBBBAa.o -> xAaBBBBBB.i
    xAaBBBBBB.o -> xBBAaAaAa.i
    xBBAaAaAa.o -> xAaAaAaAa.i
  }
}
