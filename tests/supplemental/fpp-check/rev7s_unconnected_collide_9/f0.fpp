# no port is connected: fpp-check -u lists them
passive component C {
  output port oxAaAaAaAa: [3] P
  sync input port ixAaAaAaAa: P
  output port oxAaAaAaBB: [3] P
  sync input port ixAaAaAaBB: P
  output port oxAaAaBBAa: [3] P
  sync input port ixAaAaBBAa: P
  output port oxAaAaBBBB: [3] P
  sync input port ixAaAaBBBB: P
  output port oxAaBBAaAa: [3] P
  sync input port ixAaBBAaAa: P
  output port oxAaBBAaBB: [3] P
  sync input port ixAaBBAaBB: P
  output port oxAaBBBBAa: [3] P
  sync input port ixAaBBBBAa: P
  output port oxAaBBBBBB: [3] P
  sync input port ixAaBBBBBB: P
  output port oxBBAaAaAa: [3] P
  sync input port ixBBAaAaAa: P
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
}
