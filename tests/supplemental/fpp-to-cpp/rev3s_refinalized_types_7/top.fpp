instance i0: C base id 256
instance i1: C base id 512
instance i2: C base id 768
instance i3: C base id 1024
instance i4: C base id 1280
instance i5: C base id 1536
instance i6: C base id 1792
instance i7: C base id 2048
instance i8: C base id 2304
deployment topology Top {
  instance i0
  instance i1
  instance i2
  instance i3
  instance i4
  instance i5
  instance i6
  instance i7
  instance i8
  telemetry packets P {
    packet P1 id 0 group 0 { i0.Ch0 }
  } omit {
    i0.Ch1, i0.Ch2, i0.Ch3, i1.Ch0, i1.Ch1, i1.Ch2, i1.Ch3, i2.Ch0, i2.Ch1, i2.Ch2, i2.Ch3, i3.Ch0, i3.Ch1, i3.Ch2, i3.Ch3, i4.Ch0, i4.Ch1, i4.Ch2, i4.Ch3, i5.Ch0, i5.Ch1, i5.Ch2, i5.Ch3, i6.Ch0, i6.Ch1, i6.Ch2, i6.Ch3, i7.Ch0, i7.Ch1, i7.Ch2, i7.Ch3, i8.Ch0, i8.Ch1, i8.Ch2, i8.Ch3
  }
}
