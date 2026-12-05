topology T {
  instance a
  instance i2
  instance i0
  instance i12
  instance i5
  instance i8
  instance i6
  instance i9
  instance i11
  instance i1
  instance i10
  instance i7
  instance i13
  instance i4
  instance i15
  instance i16
  instance i14
  instance i3
  connections G0 {
    i0.pout[1] -> a.pin
    a.pout -> i2.pin
    i14.pout -> a.pin[13]
    i8.pout -> a.pin[0]
    i7.pout -> a.pin[4]
    a.pout[4] -> i7.pin
    i11.pout -> a.pin
    i3.pout -> a.pin[10]
    i6.pout -> a.pin
    i0.pout -> a.pin
    a.pout[13] -> i14.pin
    i9.pout -> a.pin
    a.pout -> i8.pin
    a.pout[14] -> i4.pin
    i16.pout -> a.pin[8]
    a.pout[11] -> i15.pin
    i1.pout -> a.pin[12]
    i15.pout -> a.pin[11]
    a.pout[10] -> i3.pin
    a.pout -> i6.pin
    a.pout -> i0.pin
    i13.pout -> a.pin
    a.pout -> i16.pin
    i4.pout -> a.pin[14]
    a.pout -> i12.pin
    a.pout[12] -> i1.pin
    a.pout[2] -> i10.pin
    a.pout[19] -> i13.pin
    a.pout -> i5.pin
    i5.pout -> a.pin
    i2.pout -> a.pin
    i10.pout -> a.pin[2]
    a.pout -> i11.pin
    a.pout -> i0.pin[1]
    a.pout -> i9.pin
    i12.pout -> a.pin
  }
}
