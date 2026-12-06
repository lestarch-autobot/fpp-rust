topology T {
  instance a
  instance AaAaBB
  instance i1
  connections G0 {
    a.pout -> i1.pin
    a.pout -> AaAaBB.pin
    i1.pout -> a.pin
    AaAaBB.pout -> a.pin[3]
  }
}
