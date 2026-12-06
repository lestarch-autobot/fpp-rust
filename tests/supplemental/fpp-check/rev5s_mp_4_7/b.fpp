topology T {
  instance a
  instance i0
  instance i1
  instance i2
  instance i3
  connections G0 {
    a.pout[1] -> i0.pin
    a.pout[0] -> i0.pin[1]
    a.pout[6] -> i2.pin
    i0.pout -> a.pin[1]
  }
  connections G1 {
    i3.pout -> a.pin
    a.pout -> i1.pin
    i1.pout -> a.pin
  }
  connections G2 {
    a.pout -> i3.pin
    i2.pout -> a.pin[6]
    i1.pout[1] -> a.pin[0]
  }
}
