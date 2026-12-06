topology T {
  instance a
  instance i1
  instance i0
  connections G0 {
    i0.pout[1] -> a.pin
    a.pout -> i0.pin[1]
    i1.pout -> a.pin[0]
  }
  connections G1 {
    a.pout -> i0.pin
    a.pout -> i1.pin
    i0.pout -> a.pin
  }
}
