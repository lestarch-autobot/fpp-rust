passive component A {}
module M { passive component A {} }
module Q0 { instance i0: M.A base id 98 }
instance i1: A base id 0x23
instance i2: A base id 22 * 7
instance i3: M.A base id 0x11F
instance i4: A base id 280
module Q5 { instance i5: A base id 0x70 }
instance i6: M.A base id 10 * 7
instance i7: A base id 0x69
instance i8: A base id 77
instance i9: M.A base id 0xf5
module Q10 { instance i10: A base id 37 * 7 }
instance i11: A base id 0xA8
instance i12: M.A base id 56
instance i13: A base id 0x0
instance i14: A base id 19 * 7
module Q15 { instance i15: M.A base id 0xFC }
instance i16: A base id 84
instance i17: A base id 0x93
instance i18: M.A base id 39 * 7
instance i19: A base id 0xE7
module Q20 { instance i20: A base id 126 }
instance i21: M.A base id 0xd2
instance i22: A base id 27 * 7
instance i23: A base id 0x77
instance i24: M.A base id 182
module Q25 { instance i25: A base id 0x31 }
instance i26: A base id 29 * 7
instance i27: M.A base id 0xC4
instance i28: A base id 217
instance i29: A base id 0xe
module Q30 { instance Z: M.A base id 1 * 7 }
instance a: A base id 0x5B
instance A: A base id 224
instance a_b: M.A base id 0x10a
instance aB: A base id 23 * 7
module Q35 { instance a1: A base id 0x2A }
instance _x: M.A base id 238
instance zz: A base id 0x1c
instance z: A base id 3 * 7
instance Zz: M.A base id 0xAF
module Q40 { instance i100: A base id 63 }
instance i09: A base id 0x8c
deployment topology D {
  instance Zz
  instance i17
  instance A
  instance Q0.i0
  instance i09
  instance zz
  instance a_b
  instance i24
  instance i21
  instance Q40.i100
  instance i8
  instance i12
  instance i1
  instance i19
  instance z
  instance i28
  instance Q10.i10
  instance Q15.i15
  instance i16
  instance i26
  instance Q30.Z
  instance i2
  instance Q25.i25
  instance i22
  instance Q5.i5
  instance i7
  instance i9
  instance i11
  instance i14
  instance aB
  instance i18
  instance i29
  instance Q20.i20
  instance i27
  instance a
  instance i13
  instance i3
  instance _x
  instance i4
  instance Q35.a1
  instance i6
  instance i23
}
