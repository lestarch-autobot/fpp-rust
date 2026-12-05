port P
passive component C {
  sync input port pIn: [40] P
  output port pOut: [40] P
}
instance i0: C base id 256
instance i1: C base id 512
instance i2: C base id 768
instance i3: C base id 1024
instance i4: C base id 1280
instance i5: C base id 1536
instance i6: C base id 1792
instance i7: C base id 2048
instance i8: C base id 2304
instance i9: C base id 2560
topology T0 {
  instance i0
  instance i1
  instance i2
  instance i3
  instance i4
  instance i5
  instance i6
  instance i7
  instance i8
  instance i9
  connections X3 {
    i9.pOut -> i2.pIn
    i1.pOut -> i7.pIn
    i4.pOut -> i2.pIn
    i1.pOut -> i8.pIn
  }
  connections X2 {
    i9.pOut -> i6.pIn
  }
  connections k {
    i9.pOut -> i2.pIn
    i9.pOut -> i0.pIn
    i8.pOut -> i1.pIn
    i0.pOut -> i0.pIn
  }
  connections Q7 {
    i3.pOut -> i9.pIn
    i0.pOut -> i7.pIn
  }
  connections z {
    i7.pOut -> i9.pIn
    i3.pOut -> i8.pIn
    i3.pOut -> i4.pIn
  }
  connections BBBB {
    i0.pOut -> i1.pIn
    i7.pOut -> i4.pIn
    i6.pOut -> i8.pIn
    i1.pOut -> i4.pIn
  }
  connections X1 {
    i3.pOut -> i8.pIn
    i4.pOut -> i0.pIn
    i1.pOut -> i9.pIn
  }
  connections Alpha {
    i6.pOut -> i1.pIn
  }
}
topology T1 {
  instance i0
  instance i1
  instance i2
  instance i3
  instance i4
  instance i5
  instance i6
  instance i7
  instance i8
  instance i9
  connections X1 {
    i6.pOut -> i6.pIn
    i6.pOut -> i1.pIn
    i9.pOut -> i3.pIn
    i4.pOut -> i5.pIn
  }
  connections AaAa {
    i4.pOut -> i5.pIn
  }
  connections G {
    i6.pOut -> i1.pIn
  }
  connections X5 {
    i3.pOut -> i1.pIn
    i0.pOut -> i0.pIn
  }
  connections z {
    i7.pOut -> i2.pIn
    i8.pOut -> i3.pIn
    i7.pOut -> i8.pIn
    i3.pOut -> i2.pIn
  }
  connections X3 {
    i6.pOut -> i1.pIn
    i6.pOut -> i6.pIn
    i3.pOut -> i0.pIn
    i4.pOut -> i9.pIn
  }
  connections X4 {
    i0.pOut -> i3.pIn
    i2.pOut -> i6.pIn
    i9.pOut -> i9.pIn
  }
  import T0
}
topology T2 {
  instance i0
  instance i1
  instance i2
  instance i3
  instance i4
  instance i5
  instance i6
  instance i7
  instance i8
  instance i9
  connections z {
    i1.pOut -> i1.pIn
    i1.pOut -> i3.pIn
    i9.pOut -> i3.pIn
    i0.pOut -> i9.pIn
  }
  connections X2 {
    i5.pOut -> i9.pIn
    i7.pOut -> i2.pIn
    i9.pOut -> i7.pIn
  }
  connections Alpha {
    i6.pOut -> i2.pIn
    i2.pOut -> i4.pIn
  }
  connections G {
    i9.pOut -> i3.pIn
    i3.pOut -> i2.pIn
  }
  connections beta {
    i6.pOut -> i7.pIn
    i9.pOut -> i1.pIn
  }
  connections X5 {
    i0.pOut -> i1.pIn
    i1.pOut -> i0.pIn
    i8.pOut -> i4.pIn
    i3.pOut -> i6.pIn
  }
  import T1
  import T0
}
topology T3 {
  instance i0
  instance i1
  instance i2
  instance i3
  instance i4
  instance i5
  instance i6
  instance i7
  instance i8
  instance i9
  connections X3 {
    i4.pOut -> i3.pIn
  }
  connections BBBB {
    i0.pOut -> i1.pIn
    i4.pOut -> i6.pIn
  }
  connections AaAa {
    i3.pOut -> i0.pIn
    i0.pOut -> i2.pIn
    i4.pOut -> i5.pIn
    i8.pOut -> i9.pIn
  }
  connections k {
    i1.pOut -> i5.pIn
    i2.pOut -> i7.pIn
  }
  connections z {
    i8.pOut -> i9.pIn
    i2.pOut -> i9.pIn
    i0.pOut -> i0.pIn
  }
  connections X2 {
    i5.pOut -> i4.pIn
    i0.pOut -> i0.pIn
    i9.pOut -> i1.pIn
    i7.pOut -> i1.pIn
  }
  connections Alpha {
    i5.pOut -> i2.pIn
    i1.pOut -> i1.pIn
    i7.pOut -> i8.pIn
  }
  import T2
  import T0
}
topology T4 {
  instance i0
  instance i1
  instance i2
  instance i3
  instance i4
  instance i5
  instance i6
  instance i7
  instance i8
  instance i9
  connections Q7 {
    i0.pOut -> i7.pIn
    i9.pOut -> i0.pIn
    i9.pOut -> i6.pIn
    i6.pOut -> i9.pIn
  }
  connections beta {
    i9.pOut -> i1.pIn
  }
  connections k {
    i1.pOut -> i1.pIn
  }
  connections AaAa {
    i6.pOut -> i5.pIn
    i6.pOut -> i9.pIn
    i7.pOut -> i7.pIn
  }
  connections X2 {
    i8.pOut -> i1.pIn
    i8.pOut -> i8.pIn
    i0.pOut -> i4.pIn
    i9.pOut -> i1.pIn
  }
  connections X4 {
    i0.pOut -> i3.pIn
    i1.pOut -> i7.pIn
    i9.pOut -> i7.pIn
    i4.pOut -> i0.pIn
  }
  import T2
  import T0
}
topology T5 {
  instance i0
  instance i1
  instance i2
  instance i3
  instance i4
  instance i5
  instance i6
  instance i7
  instance i8
  instance i9
  connections z {
    i3.pOut -> i6.pIn
    i3.pOut -> i3.pIn
    i6.pOut -> i3.pIn
  }
  connections X3 {
    i3.pOut -> i2.pIn
    i2.pOut -> i7.pIn
    i5.pOut -> i0.pIn
  }
  connections BBBB {
    i4.pOut -> i2.pIn
  }
  connections beta {
    i7.pOut -> i7.pIn
  }
  connections X2 {
    i3.pOut -> i6.pIn
    i6.pOut -> i8.pIn
    i7.pOut -> i5.pIn
  }
  connections k {
    i5.pOut -> i1.pIn
    i0.pOut -> i4.pIn
    i9.pOut -> i0.pIn
    i4.pOut -> i9.pIn
  }
  connections AaAa {
    i4.pOut -> i9.pIn
    i0.pOut -> i2.pIn
    i6.pOut -> i7.pIn
  }
  connections X5 {
    i0.pOut -> i4.pIn
    i3.pOut -> i2.pIn
  }
  connections Q7 {
    i1.pOut -> i7.pIn
  }
  import T4
}
topology T6 {
  instance i0
  instance i1
  instance i2
  instance i3
  instance i4
  instance i5
  instance i6
  instance i7
  instance i8
  instance i9
  connections AaAa {
    i7.pOut -> i8.pIn
  }
  connections X5 {
    i2.pOut -> i3.pIn
  }
  connections z {
    i5.pOut -> i8.pIn
    i8.pOut -> i8.pIn
    i9.pOut -> i2.pIn
  }
  connections k {
    i3.pOut -> i1.pIn
    i6.pOut -> i6.pIn
    i2.pOut -> i7.pIn
    i7.pOut -> i3.pIn
  }
  connections X2 {
    i6.pOut -> i8.pIn
  }
  connections Alpha {
    i7.pOut -> i5.pIn
    i3.pOut -> i1.pIn
    i1.pOut -> i3.pIn
  }
  connections Q7 {
    i6.pOut -> i1.pIn
    i4.pOut -> i8.pIn
  }
  import T2
  import T0
}
topology Top {
  import T2
  import T4
  import T0
  import T5
  import T1
  import T6
  import T3
  connections G { i0.pOut -> i1.pIn }
}
