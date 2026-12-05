module M {
interface If14 {
  guarded input port x5i0: M.P8
  output port x5o1: M.P8
  output port x5o2: M.P8
  output port x5o3: [6] M.P8
  output port x5o4: [6] M.P8
}
}
module K {
instance i20: M.C15 base id 0x50000
}
module M {
instance i21: M.C15 base id 0x60000
}
module M {
instance i23: M.C15 base id 0x80000
}
instance i27: M.C15 base id 0xC0000
module M {
instance i33: M.C15 base id 0x120000
}
module M {
instance i44: M.C15 base id 0x1D0000
}
module K {
instance i47: M.C15 base id 0x200000
}
module M {
instance i48: M.C15 base id 0x210000
}
module M {
instance i49: M.C15 base id 0x220000
}
module M {
module N {
topology Top50 {
  instance M.i45
  instance i22
  instance M.i48
  instance M.i41
  instance K.i36
  connections G0 {

  }
  connections G1 {

  }
}
}
}
