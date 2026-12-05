topology T {
  instance a
  instance i0
  instance AaAaAa
  instance BBAa
  instance i4
  instance i3
  connections G0 {
    a.pout -> i4.pin
    a.pout[1] -> BBAa.pin
    a.pout -> i0.pin[1]
    BBAa.pout -> a.pin[1]
    a.pout -> i3.pin
    i4.pout -> a.pin[0]
  }
  connections G1 {
    a.pout -> i0.pin
    AaAaAa.pout -> a.pin
    i0.pout -> a.pin
    i3.pout -> a.pin[3]
    i0.pout[1] -> a.pin
    a.pout -> AaAaAa.pin
  }
}
