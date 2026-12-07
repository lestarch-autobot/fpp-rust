# every instance has more connections than ports: automatic numbering fails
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
  connections G0 {
    xAaAaAaAa.o -> xAaAaAaAa.i
    xAaAaAaAa.o -> xAaAaAaBB.i
    xAaAaAaAa.o -> xAaAaBBAa.i
  }
  connections G1 {
    xAaAaAaBB.o -> xAaAaAaAa.i
    xAaAaAaBB.o -> xAaAaAaBB.i
    xAaAaAaBB.o -> xAaAaBBAa.i
  }
  connections G2 {
    xAaAaBBAa.o -> xAaAaAaAa.i
    xAaAaBBAa.o -> xAaAaAaBB.i
    xAaAaBBAa.o -> xAaAaBBAa.i
  }
  connections G3 {
    xAaAaBBBB.o -> xAaAaAaAa.i
    xAaAaBBBB.o -> xAaAaAaBB.i
    xAaAaBBBB.o -> xAaAaBBAa.i
  }
  connections G4 {
    xAaBBAaAa.o -> xAaAaAaAa.i
    xAaBBAaAa.o -> xAaAaAaBB.i
    xAaBBAaAa.o -> xAaAaBBAa.i
  }
  connections G5 {
    xAaBBAaBB.o -> xAaAaAaAa.i
    xAaBBAaBB.o -> xAaAaAaBB.i
    xAaBBAaBB.o -> xAaAaBBAa.i
  }
  connections G6 {
    xAaBBBBAa.o -> xAaAaAaAa.i
    xAaBBBBAa.o -> xAaAaAaBB.i
    xAaBBBBAa.o -> xAaAaBBAa.i
  }
  connections G7 {
    xAaBBBBBB.o -> xAaAaAaAa.i
    xAaBBBBBB.o -> xAaAaAaBB.i
    xAaBBBBBB.o -> xAaAaBBAa.i
  }
  connections G8 {
    xBBAaAaAa.o -> xAaAaAaAa.i
    xBBAaAaAa.o -> xAaAaAaBB.i
    xBBAaAaAa.o -> xAaAaBBAa.i
  }
}
