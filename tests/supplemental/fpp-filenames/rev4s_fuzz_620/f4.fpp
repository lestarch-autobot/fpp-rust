module M {
instance Aai28: M.C25 base id 0x30000 queue size 10
}
module M {
instance i31: M.C25 base id 0x60000 queue size 10
}
module M {
interface If22 {
  output port x2o0: [2] M.N.P17
  guarded input port x2i1: [6] M.N.P17
  sync input port x2i2: [3] M.N.P17
  output port x2o3: [6] M.N.P17
  output port x2o4: [6] M.N.P17
  sync input port x2i5: M.N.P17
  guarded input port x2i6: [3] M.N.P17
}
}
module K {
instance i57: M.C25 base id 0x200000 queue size 10
}
module M {
interface If23 {
  output port x3o0: M.N.P17
  output port x3o1: [2] M.N.P17
  sync input port x3i2: [3] M.N.P17
  output port x3o3: [3] M.N.P17
  output port x3o4: M.N.P17
  output port x3o5: [6] M.N.P17
  guarded input port x3i6: M.N.P17
}
}
module M {
instance i33: M.C25 base id 0x80000 queue size 10
}
module M {
module N {
instance i29: M.C25 base id 0x40000 queue size 10
}
}
module M {
module N {
instance i38: M.C25 base id 0xD0000 queue size 10
}
}
module M {
instance BBi42: M.C25 base id 0x110000 queue size 10
}
