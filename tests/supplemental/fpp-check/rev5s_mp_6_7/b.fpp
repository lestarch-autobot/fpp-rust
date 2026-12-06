topology T {
  instance a
  instance i1
  instance i0
  instance i3
  instance i5
  instance i2
  instance i4
  connections G0 {
    i4.pout -> a.pin[8]
    a.pout[7] -> i3.pin
    i3.pout -> a.pin
    a.pout[1] -> i1.pin
    a.pout[5] -> i2.pin
    a.pout[8] -> i4.pin
  }
  connections G1 {
    i0.pout -> a.pin
    i5.pout -> a.pin[6]
    a.pout[0] -> i0.pin
    i1.pout -> a.pin[1]
    a.pout -> i5.pin
    i2.pout -> a.pin[5]
  }
}
