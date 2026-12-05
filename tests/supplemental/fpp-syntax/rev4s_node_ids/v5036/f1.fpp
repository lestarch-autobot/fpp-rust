module M {
module N {
interface If10 {
  output port x1o0: M.P8
  output port x1o1: [2] M.P8
  output port x1o2: [2] M.P8
  sync input port x1i3: [2] M.P8
  output port x1o4: M.P8
  import M.If9
}
}
}
module M {
interface If11 {
  sync input port x2i0: M.P8
  sync input port x2i1: [6] M.P8
  guarded input port x2i2: [2] M.P8
  output port x2o3: [2] M.P8
}
}
module M {
module N {
interface If12 {
  output port x3o0: M.P8
  output port x3o1: [6] M.P8
  output port x3o2: [2] M.P8
  sync input port x3i3: M.P8
  sync input port x3i4: [6] M.P8
}
}
}
module M {
interface If13 {
  guarded input port x4i0: M.P8
  output port x4o1: M.P8
  sync input port x4i2: [6] M.P8
  guarded input port x4i3: [6] M.P8
  guarded input port x4i4: [3] M.P8
  guarded input port x4i5: M.P8
  guarded input port x4i6: [3] M.P8
  output port x4o7: [1] M.P8
  output port x4o8: M.P8
}
}
module M {
instance i17: M.C15 base id 0x20000
}
instance i28: M.C15 base id 0xD0000
module M {
instance i31: M.C15 base id 0x100000
}
module K {
instance i36: M.C15 base id 0x150000
}
module K {
instance i39: M.C15 base id 0x180000
}
module M {
instance i46: M.C15 base id 0x1F0000
}
module M {
topology Top51 {
  instance M.Aai42
  instance M.i49
  import M.N.Top50
  instance M.i30
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {

  }
  connections G1 {

  }
  connections G2 {

  }
  connections G3 {

  }
  connections G4 {

  }
}
}
