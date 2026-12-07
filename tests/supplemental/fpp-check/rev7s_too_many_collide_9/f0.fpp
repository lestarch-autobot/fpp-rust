# every instance has an output port connected twice at the same number
passive component C {
  output port o: [2] P
  sync input port i: P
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
    xAaAaAaAa.o[0] -> xAaAaAaAa.i
    xAaAaAaAa.o[0] -> xBBAaAaAa.i
    xAaAaAaBB.o[0] -> xAaAaAaAa.i
    xAaAaAaBB.o[0] -> xBBAaAaAa.i
    xAaAaBBAa.o[0] -> xAaAaAaAa.i
    xAaAaBBAa.o[0] -> xBBAaAaAa.i
    xAaAaBBBB.o[0] -> xAaAaAaAa.i
    xAaAaBBBB.o[0] -> xBBAaAaAa.i
    xAaBBAaAa.o[0] -> xAaAaAaAa.i
    xAaBBAaAa.o[0] -> xBBAaAaAa.i
    xAaBBAaBB.o[0] -> xAaAaAaAa.i
    xAaBBAaBB.o[0] -> xBBAaAaAa.i
    xAaBBBBAa.o[0] -> xAaAaAaAa.i
    xAaBBBBAa.o[0] -> xBBAaAaAa.i
    xAaBBBBBB.o[0] -> xAaAaAaAa.i
    xAaBBBBBB.o[0] -> xBBAaAaAa.i
    xBBAaAaAa.o[0] -> xAaAaAaAa.i
    xBBAaAaAa.o[0] -> xBBAaAaAa.i
  }
}
