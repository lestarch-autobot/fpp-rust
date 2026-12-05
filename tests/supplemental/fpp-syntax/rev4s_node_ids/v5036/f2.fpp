module M {
interface If9 {
  output port x0o0: [6] M.P8
  guarded input port x0i1: [3] M.P8
  output port x0o2: M.P8
  guarded input port x0i3: [3] M.P8
  guarded input port x0i4: [1] M.P8
}
}
module M {
instance Aai19: M.C15 base id 0x40000
}
module K {
instance i24: M.C15 base id 0x90000
}
module K {
instance i35: M.C15 base id 0x140000
}
module M {
instance i45: M.C15 base id 0x1E0000
}
module K {
topology AaTop52 {
  import M.Top51
  instance M.Aai42
  instance M.i49
  instance K.i35
  instance i27
  instance M.i34
  connections G0 {

  }
}
}
