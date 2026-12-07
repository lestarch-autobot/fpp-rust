# valid: one graph per name, connections in reverse order, numbering automatic
passive component C {
  output port o: [40] P
  sync input port i: [40] P
  output port q: [40] Q
  sync input port r: [40] Q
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
  connections GxBBAaAaAa {
    xBBAaAaAa.o -> xAaAaAaAa.i
    xBBAaAaAa.q -> xAaAaAaAa.r
    xAaBBBBBB.o -> xAaAaAaBB.i
    xAaBBBBBB.q -> xAaAaBBBB.r
    xAaBBBBAa.o -> xAaAaBBAa.i
    xAaBBBBAa.q -> xAaBBBBAa.r
    xAaBBAaBB.o -> xAaAaBBBB.i
    xAaBBAaBB.q -> xAaAaAaAa.r
    xAaBBAaAa.o -> xAaBBAaAa.i
    xAaBBAaAa.q -> xAaAaBBBB.r
    xAaAaBBBB.o -> xAaBBAaBB.i
    xAaAaBBBB.q -> xAaBBBBAa.r
    xAaAaBBAa.o -> xAaBBBBAa.i
    xAaAaBBAa.q -> xAaAaAaAa.r
    xAaAaAaBB.o -> xAaBBBBBB.i
    xAaAaAaBB.q -> xAaAaBBBB.r
    xAaAaAaAa.o -> xBBAaAaAa.i
    xAaAaAaAa.q -> xAaBBBBAa.r
  }
  connections GxAaBBBBBB {
    xBBAaAaAa.o -> xAaAaAaBB.i
    xBBAaAaAa.q -> xAaAaAaBB.r
    xAaBBBBBB.o -> xAaAaBBAa.i
    xAaBBBBBB.q -> xAaBBAaAa.r
    xAaBBBBAa.o -> xAaAaBBBB.i
    xAaBBBBAa.q -> xAaBBBBBB.r
    xAaBBAaBB.o -> xAaBBAaAa.i
    xAaBBAaBB.q -> xAaAaAaBB.r
    xAaBBAaAa.o -> xAaBBAaBB.i
    xAaBBAaAa.q -> xAaBBAaAa.r
    xAaAaBBBB.o -> xAaBBBBAa.i
    xAaAaBBBB.q -> xAaBBBBBB.r
    xAaAaBBAa.o -> xAaBBBBBB.i
    xAaAaBBAa.q -> xAaAaAaBB.r
    xAaAaAaBB.o -> xBBAaAaAa.i
    xAaAaAaBB.q -> xAaBBAaAa.r
    xAaAaAaAa.o -> xAaAaAaAa.i
    xAaAaAaAa.q -> xAaBBBBBB.r
  }
  connections GxAaBBBBAa {
    xBBAaAaAa.o -> xAaAaBBAa.i
    xBBAaAaAa.q -> xAaAaBBAa.r
    xAaBBBBBB.o -> xAaAaBBBB.i
    xAaBBBBBB.q -> xAaBBAaBB.r
    xAaBBBBAa.o -> xAaBBAaAa.i
    xAaBBBBAa.q -> xBBAaAaAa.r
    xAaBBAaBB.o -> xAaBBAaBB.i
    xAaBBAaBB.q -> xAaAaBBAa.r
    xAaBBAaAa.o -> xAaBBBBAa.i
    xAaBBAaAa.q -> xAaBBAaBB.r
    xAaAaBBBB.o -> xAaBBBBBB.i
    xAaAaBBBB.q -> xBBAaAaAa.r
    xAaAaBBAa.o -> xBBAaAaAa.i
    xAaAaBBAa.q -> xAaAaBBAa.r
    xAaAaAaBB.o -> xAaAaAaAa.i
    xAaAaAaBB.q -> xAaBBAaBB.r
    xAaAaAaAa.o -> xAaAaAaBB.i
    xAaAaAaAa.q -> xBBAaAaAa.r
  }
  connections GxAaBBAaBB {
    xBBAaAaAa.o -> xAaAaBBBB.i
    xBBAaAaAa.q -> xAaAaBBBB.r
    xAaBBBBBB.o -> xAaBBAaAa.i
    xAaBBBBBB.q -> xAaBBBBAa.r
    xAaBBBBAa.o -> xAaBBAaBB.i
    xAaBBBBAa.q -> xAaAaAaAa.r
    xAaBBAaBB.o -> xAaBBBBAa.i
    xAaBBAaBB.q -> xAaAaBBBB.r
    xAaBBAaAa.o -> xAaBBBBBB.i
    xAaBBAaAa.q -> xAaBBBBAa.r
    xAaAaBBBB.o -> xBBAaAaAa.i
    xAaAaBBBB.q -> xAaAaAaAa.r
    xAaAaBBAa.o -> xAaAaAaAa.i
    xAaAaBBAa.q -> xAaAaBBBB.r
    xAaAaAaBB.o -> xAaAaAaBB.i
    xAaAaAaBB.q -> xAaBBBBAa.r
    xAaAaAaAa.o -> xAaAaBBAa.i
    xAaAaAaAa.q -> xAaAaAaAa.r
  }
  connections GxAaBBAaAa {
    xBBAaAaAa.o -> xAaBBAaAa.i
    xBBAaAaAa.q -> xAaBBAaAa.r
    xAaBBBBBB.o -> xAaBBAaBB.i
    xAaBBBBBB.q -> xAaBBBBBB.r
    xAaBBBBAa.o -> xAaBBBBAa.i
    xAaBBBBAa.q -> xAaAaAaBB.r
    xAaBBAaBB.o -> xAaBBBBBB.i
    xAaBBAaBB.q -> xAaBBAaAa.r
    xAaBBAaAa.o -> xBBAaAaAa.i
    xAaBBAaAa.q -> xAaBBBBBB.r
    xAaAaBBBB.o -> xAaAaAaAa.i
    xAaAaBBBB.q -> xAaAaAaBB.r
    xAaAaBBAa.o -> xAaAaAaBB.i
    xAaAaBBAa.q -> xAaBBAaAa.r
    xAaAaAaBB.o -> xAaAaBBAa.i
    xAaAaAaBB.q -> xAaBBBBBB.r
    xAaAaAaAa.o -> xAaAaBBBB.i
    xAaAaAaAa.q -> xAaAaAaBB.r
  }
  connections GxAaAaBBBB {
    xBBAaAaAa.o -> xAaBBAaBB.i
    xBBAaAaAa.q -> xAaBBAaBB.r
    xAaBBBBBB.o -> xAaBBBBAa.i
    xAaBBBBBB.q -> xBBAaAaAa.r
    xAaBBBBAa.o -> xAaBBBBBB.i
    xAaBBBBAa.q -> xAaAaBBAa.r
    xAaBBAaBB.o -> xBBAaAaAa.i
    xAaBBAaBB.q -> xAaBBAaBB.r
    xAaBBAaAa.o -> xAaAaAaAa.i
    xAaBBAaAa.q -> xBBAaAaAa.r
    xAaAaBBBB.o -> xAaAaAaBB.i
    xAaAaBBBB.q -> xAaAaBBAa.r
    xAaAaBBAa.o -> xAaAaBBAa.i
    xAaAaBBAa.q -> xAaBBAaBB.r
    xAaAaAaBB.o -> xAaAaBBBB.i
    xAaAaAaBB.q -> xBBAaAaAa.r
    xAaAaAaAa.o -> xAaBBAaAa.i
    xAaAaAaAa.q -> xAaAaBBAa.r
  }
  connections GxAaAaBBAa {
    xBBAaAaAa.o -> xAaBBBBAa.i
    xBBAaAaAa.q -> xAaBBBBAa.r
    xAaBBBBBB.o -> xAaBBBBBB.i
    xAaBBBBBB.q -> xAaAaAaAa.r
    xAaBBBBAa.o -> xBBAaAaAa.i
    xAaBBBBAa.q -> xAaAaBBBB.r
    xAaBBAaBB.o -> xAaAaAaAa.i
    xAaBBAaBB.q -> xAaBBBBAa.r
    xAaBBAaAa.o -> xAaAaAaBB.i
    xAaBBAaAa.q -> xAaAaAaAa.r
    xAaAaBBBB.o -> xAaAaBBAa.i
    xAaAaBBBB.q -> xAaAaBBBB.r
    xAaAaBBAa.o -> xAaAaBBBB.i
    xAaAaBBAa.q -> xAaBBBBAa.r
    xAaAaAaBB.o -> xAaBBAaAa.i
    xAaAaAaBB.q -> xAaAaAaAa.r
    xAaAaAaAa.o -> xAaBBAaBB.i
    xAaAaAaAa.q -> xAaAaBBBB.r
  }
  connections GxAaAaAaBB {
    xBBAaAaAa.o -> xAaBBBBBB.i
    xBBAaAaAa.q -> xAaBBBBBB.r
    xAaBBBBBB.o -> xBBAaAaAa.i
    xAaBBBBBB.q -> xAaAaAaBB.r
    xAaBBBBAa.o -> xAaAaAaAa.i
    xAaBBBBAa.q -> xAaBBAaAa.r
    xAaBBAaBB.o -> xAaAaAaBB.i
    xAaBBAaBB.q -> xAaBBBBBB.r
    xAaBBAaAa.o -> xAaAaBBAa.i
    xAaBBAaAa.q -> xAaAaAaBB.r
    xAaAaBBBB.o -> xAaAaBBBB.i
    xAaAaBBBB.q -> xAaBBAaAa.r
    xAaAaBBAa.o -> xAaBBAaAa.i
    xAaAaBBAa.q -> xAaBBBBBB.r
    xAaAaAaBB.o -> xAaBBAaBB.i
    xAaAaAaBB.q -> xAaAaAaBB.r
    xAaAaAaAa.o -> xAaBBBBAa.i
    xAaAaAaAa.q -> xAaBBAaAa.r
  }
  connections GxAaAaAaAa {
    xBBAaAaAa.o -> xBBAaAaAa.i
    xBBAaAaAa.q -> xBBAaAaAa.r
    xAaBBBBBB.o -> xAaAaAaAa.i
    xAaBBBBBB.q -> xAaAaBBAa.r
    xAaBBBBAa.o -> xAaAaAaBB.i
    xAaBBBBAa.q -> xAaBBAaBB.r
    xAaBBAaBB.o -> xAaAaBBAa.i
    xAaBBAaBB.q -> xBBAaAaAa.r
    xAaBBAaAa.o -> xAaAaBBBB.i
    xAaBBAaAa.q -> xAaAaBBAa.r
    xAaAaBBBB.o -> xAaBBAaAa.i
    xAaAaBBBB.q -> xAaBBAaBB.r
    xAaAaBBAa.o -> xAaBBAaBB.i
    xAaAaBBAa.q -> xBBAaAaAa.r
    xAaAaAaBB.o -> xAaBBBBAa.i
    xAaAaAaBB.q -> xAaAaBBAa.r
    xAaAaAaAa.o -> xAaBBBBBB.i
    xAaAaAaAa.q -> xAaBBAaBB.r
  }
}
