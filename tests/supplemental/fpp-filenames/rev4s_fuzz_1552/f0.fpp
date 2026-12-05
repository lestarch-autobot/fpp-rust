module M {
array A13 = [M.c1] E12
}
module M {
instance i40: C27 base id 0xC0000 queue size 10
}
module M {
dictionary type T6 = M.N.T2
}
module K {
constant Aac5 = 23
}
instance i32: C27 base id 0x40000 queue size 10
module K {
port P17(a0: string, a1: I32, ref a2: S9)
}
module M {
port P19(a0: I32, a1: T7)
}
module M {
topology Top45 {
  instance M.N.Aai37
  instance K.i29
  instance K.i30
  instance M.N.i38
  instance M.i34
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  command connections instance Fx.cmdDisp
  text event connections instance Fx.txtLog
  connections G0 {
    M.N.Aai37.po0 -> M.i34.x3i13
    M.N.Aai37.po1 -> M.i34.x0i1[0]
    K.i29.po0 -> M.i34.x0i1[0]
    K.i29.po4[0] -> M.i34.x3i13[0]
    K.i30.po4[0] -> M.i34.x0i0
    K.i30.po0 -> M.i34.x0i0
  }
}
}
module M {
instance i39: C27 base id 0xB0000 queue size 10
}
module M {
port P16(a0: M.N.T2, a1: I64)
}
module K {
instance i33: C27 base id 0x50000 queue size 10
}
module M {
deployment topology Top48 {
  instance M.i35
  instance K.i29
  instance M.i36
  instance M.N.i38
  instance M.i40
  instance M.i34
  instance i32
  instance M.i39
  instance M.N.Aai37
  instance M.i31
  instance K.i30
  instance K.i33
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      
    }
    packet Pk1 id 2 group 2 {
      
    }
    packet Pk2 group 2 {
      
    }
    packet Pk3 id 6 group 3 {
      
    }
    packet Pk4 group 0 {
      
    }
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 0 {
      
    }
    packet Pk1 group 2 {
      
    }
    packet Pk2 group 1 {
      
    }
    packet Pk3 group 0 {
      
    }
    packet Pk4 group 0 {
      
    }
    packet Pk5 id 10 group 0 {
      
    }
  }
  telemetry packets PS2 {
    packet Pk0 group 3 {
      
    }
    packet Pk1 id 2 group 3 {
      
    }
    packet Pk2 group 2 {
      
    }
    packet Pk3 id 6 group 3 {
      
    }
    packet Pk4 group 0 {
      
    }
  } omit {
    
  }
  telemetry packets PS3 {
    packet Pk0 group 2 {
      
    }
    packet Pk1 id 2 group 3 {
      
    }
    packet Pk2 id 4 group 2 {
      
    }
    packet Pk3 id 6 group 2 {
      
    }
    packet Pk4 id 8 group 3 {
      
    }
    packet Pk5 id 10 group 3 {
      
    }
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 1 {
      
    }
    packet Pk1 id 2 group 2 {
      
    }
    packet Pk2 id 4 group 1 {
      
    }
    packet Pk3 group 0 {
      
    }
    packet Pk4 id 8 group 0 {
      
    }
    packet Pk5 id 10 group 1 {
      
    }
    packet Pk6 id 12 group 2 {
      
    }
    packet Pk7 group 1 {
      
    }
    packet Pk8 group 3 {
      
    }
  } omit {
    
  }
}
}
dictionary constant c10 = 7
queued component C27 {
  time get port timeGetOut
  event port eventOut
  param set port prmSetOut
  command resp port cmdResponseOut
  product get port productGetOut
  sync product recv port productRecvIn
  telemetry port tlmOut
  command reg port cmdRegOut
  command recv port cmdIn
  product send port productSendOut
  param get port prmGetOut
  product request port productRequestOut
  text event port textEventOut
  output port po0: M.P16
  output port po1: [3] M.P16
  sync input port pi2: [3] M.P21
  sync input port pi3: [2] M.P18
  output port po4: [2] M.P16
  async command NOP
  event ev0() severity diagnostic id 0x0 format "e"
  event ev1() severity warning low id 0x3 format "e"
  sync command cmd0(a0: M.A13)
  guarded command cmd1(a0: M.N.T2)
  guarded command cmd2()
  sync command cmd3(a0: M.N.AaS11, a1: M.T6)
  async command cmd4()
  param prm0: I32 default 1 id 0x0
  param prm1: F32 default 1 id 0x3
  param prm2: I8 default 1
  product record rec0: S9 id 0x0
  product record rec1: M.T6
  product record rec2: S9 array
  product record rec3: M.T6
  product record rec4: string
  product record rec5: F64 id 0xF
  product record rec6: F64 array id 0x12
  product record rec7: M.N.T2 array
  product record rec8: S9 array id 0x18
  product record rec9: E12 id 0x1B
  product record rec10: I16
  product record rec11: M.A13 array
  product record rec12: M.N.T2
  product record rec13: M.T6
  product record rec14: I32 id 0x2A
  product record rec15: M.T15 id 0x2D
  product record rec16: I32 id 0x30
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2 id 0x6
  product container cont3
  product container cont4 id 0xC
  product container cont5 id 0xF
  internal port ip0()
  internal port ip1(a0: I32)
  internal port ip2()
  internal port ip3(a0: F32, a1: I16)
  internal port ip4(a0: string size 39, a1: I8)
  internal port ip5()
  internal port ip6()
  internal port ip7()
  internal port ip8(a0: M.T6)
}
dictionary struct S9 { f0: M.T6, f4: I8, f3: I64, f2: U32, f1: I8 }
active component C28 {
  command reg port cmdRegOut
  param set port prmSetOut
  sync product recv port productRecvIn
  product request port productRequestOut
  product send port productSendOut
  command recv port cmdIn
  telemetry port tlmOut
  command resp port cmdResponseOut
  product get port productGetOut
  param get port prmGetOut
  event port eventOut
  time get port timeGetOut
  text event port textEventOut
  product record rec1: I64
  param prm0: I64 default 1
  product record rec0: E12
  product container cont8
  output port po0: M.P18
  param prm3: U32 default 1
  product container cont5
  param prm1: F64 default 1
  product record rec3: M.A13
  import M.BBIf25
  product container cont1
  sync command cmd5(a0: T7)
  product record rec5: T7 array
  sync command cmd1(a0: I64)
  guarded command cmd4(a0: M.N.T2, a1: M.N.T2)
  event ev0() severity warning low format "e"
  product container cont4
  product container cont7
  param prm2: I64 default 1
  product container cont3
  product container cont2
  product record rec4: T7
  sync command cmd3(a0: I16, a1: M.T6)
  async command NOP
  product record rec2: M.N.AaS11
  product container cont6
  product container cont0
  guarded command cmd0(a0: M.T6)
  param prm4: U16 default 1
  async command cmd2(a0: bool, a1: T7)
}
module M {
module N {
interface If22 {
  guarded input port x0i0: M.P16
  sync input port x0i1: M.P16
  output port x0o2: M.P21
  sync input port x0i3: [1] M.P21
  output port x0o4: M.P21
  sync input port x0i5: [2] K.P17
}
}
}
module M {
port P18()
}
module M {
deployment topology Top47 {
  instance M.i39
  instance M.N.i38
  instance M.i34
  instance K.i29
  instance M.i36
  instance i32
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc { M.i34, M.N.i38, M.i36, M.i39, i32, K.i29 }
  connections G0 {
    i32.po0 -> M.i34.x0i1
    unmatched K.i29.po1 -> M.i34.x0i1
    unmatched M.i34.x3o30 -> M.i34.x0i5[0]
    unmatched M.N.i38.po0 -> M.i34.x0i0
  }
  connections G1 {
    M.i36.po4[0] -> M.i34.x0i1
    unmatched M.i34.x3o15 -> M.i34.x3i24
    M.i36.po0 -> M.i34.x0i1[0]
    unmatched K.i29.po4 -> M.i34.x3i13
    K.i29.po1 -> M.i34.x0i1[0]
    i32.po4 -> M.i34.x0i1[0]
    M.i36.po1 -> M.i34.x0i1
    K.i29.po0[0] -> M.i34.x3i13[0]
    M.i34.po0 -> M.i34.x3i33
    unmatched M.i36.po1 -> M.i34.x3i13
    M.N.i38.po1[0] -> M.i34.x0i0
    unmatched M.N.i38.po4[0] -> M.i34.x3i13
    unmatched M.i34.x3o25 -> M.i34.x0i0
    M.i36.po1 -> M.i34.x3i13
  }
  telemetry packets PS0 {
    packet Pk0 group 0 {
      
    }
    packet Pk1 group 3 {
      
    }
    packet Pk2 group 3 {
      
    }
    packet Pk3 group 0 {
      
    }
    packet Pk4 id 8 group 0 {
      
    }
    packet Pk5 id 10 group 2 {
      
    }
  }
}
}
module K {
instance i29: C27 base id 0x10000 queue size 10
}
dictionary type T7 = M.T6
module M {
instance i35: C27 base id 0x70000 queue size 10
}
deployment topology Top43 {
  instance M.i36
  import M.Top42
  instance K.i33
  instance M.i40
  instance i32
  instance M.N.i38
  instance K.i30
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
  telemetry packets PS0 {
    packet Pk0 id 0 group 2 {
      
    }
    packet Pk1 id 2 group 2 {
      
    }
    packet Pk2 group 0 {
      
    }
    packet Pk3 id 6 group 3 {
      
    }
    packet Pk4 id 8 group 1 {
      
    }
    packet Pk5 id 10 group 3 {
      
    }
    packet Pk6 id 12 group 0 {
      
    }
    packet Pk7 id 14 group 2 {
      
    }
    packet Pk8 id 16 group 1 {
      
    }
  } omit {
    
  }
  telemetry packets PS1 {
    packet Pk0 group 1 {
      
    }
    packet Pk1 id 2 group 1 {
      
    }
    packet Pk2 id 4 group 0 {
      
    }
    packet Pk3 group 1 {
      
    }
    packet Pk4 group 1 {
      
    }
    packet Pk5 id 10 group 1 {
      
    }
  }
  telemetry packets PS2 {
    packet Pk0 group 3 {
      
    }
    packet Pk1 id 2 group 0 {
      
    }
    packet Pk2 id 4 group 0 {
      
    }
    packet Pk3 group 3 {
      
    }
    packet Pk4 group 3 {
      
    }
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 2 {
      
    }
    packet Pk1 group 2 {
      
    }
    packet Pk2 id 4 group 1 {
      
    }
    packet Pk3 group 0 {
      
    }
    packet Pk4 group 0 {
      
    }
    packet Pk5 id 10 group 2 {
      
    }
  } omit {
    
  }
  telemetry packets PS4 {
    packet Pk0 id 0 group 1 {
      
    }
    packet Pk1 group 2 {
      
    }
    packet Pk2 group 2 {
      
    }
    packet Pk3 group 1 {
      
    }
    packet Pk4 group 2 {
      
    }
    packet Pk5 group 2 {
      
    }
    packet Pk6 id 12 group 2 {
      
    }
    packet Pk7 id 14 group 0 {
      
    }
    packet Pk8 group 2 {
      
    }
  }
}
module M {
module N {
deployment topology Top41 {
  instance M.i39
  instance i32
  instance M.i31
  instance M.i40
  instance M.i34
  instance K.i29
  instance M.i35
  instance K.i33
  instance M.N.Aai37
  instance M.N.i38
  instance K.i30
  instance M.i36
}
}
}
module M {
instance i31: C27 base id 0x30000 queue size 10
}
module M {
module N {
dictionary type T2 = F32
}
}
module M {
type T15 = M.A13
}
module M {
module N {
dictionary struct AaS11 { f1: M.N.T2, f0: I64, f2: T7 }
}
}
module M {
instance i34: C28 base id 0x60000 queue size 10 stack size 1024 priority 5
}
interface If23 {
  output port x1o0: M.P21
  output port x1o1: M.P16
  sync input port x1i2: M.P20
  output port x1o3: [6] M.P18
  output port x1o4: [6] M.P21
  import M.N.If22
}
topology Top49 {
  instance M.i35
  instance M.i36
  instance M.N.i38
  import M.Top42
  instance K.i30
  instance M.i31
  instance i32
  import M.Top45
  instance M.i34
  instance K.i33
  instance M.i40
  instance K.i29
  instance M.i39
  instance M.N.Aai37
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  text event connections instance Fx.txtLog
  command connections instance Fx.cmdDisp { M.N.Aai37 }
  param connections instance Fx.prmDb
  connections G0 {
    K.i33.po1[0] -> M.i34.x0i0[0]
    M.i31.po1 -> M.i34.x0i0[0]
    M.i40.po4 -> M.i34.x3i13
    M.N.i38.po4[0] -> M.i34.x0i0[0]
    K.i33.po1 -> M.i34.x0i0
    M.i39.po1 -> M.i34.x3i13[0]
    M.i34.x3o0[0] -> M.i34.x3i24[1]
    M.i35.po1 -> M.i34.x0i1[0]
    M.i39.po4 -> M.i34.x0i0
    M.i36.po0[0] -> M.i34.x3i13
    M.i39.po4[1] -> M.i34.x0i1
    M.i40.po1[0] -> M.i34.x3i13[1]
    M.i31.po1 -> M.i34.x3i13[1]
    K.i30.po1 -> M.i34.x3i13
    M.i31.po1 -> M.i34.x0i1[0]
    M.i35.po4[0] -> M.i34.x0i0[0]
    K.i29.po1 -> M.i34.x0i1[0]
    M.i39.po1 -> M.i34.x0i0
    K.i30.po0 -> M.i34.x3i13[1]
    M.i36.po1[0] -> M.i34.x0i0
    M.N.Aai37.po4[0] -> M.i34.x0i0
    K.i29.po4[0] -> M.i34.x3i13
    M.i39.po0 -> M.i34.x0i1
    K.i29.po4 -> M.i34.x0i0[0]
    M.i34.x0o4 -> M.N.Aai37.pi2
    M.i35.po0 -> M.i34.x0i1
    M.i40.po1[1] -> M.i34.x3i13[1]
    i32.po4 -> M.i34.x0i0[0]
    K.i33.po0 -> M.i34.x0i1
    M.i35.po4 -> M.i34.x3i13
  }
  connections G1 {
    M.i36.po1 -> M.i34.x0i0
    M.i40.po0 -> M.i34.x0i0[0]
    M.i35.po1 -> M.i34.x0i1[0]
    M.N.i38.po1 -> M.i34.x0i1[0]
    K.i30.po1[1] -> M.i34.x0i0[0]
  }
  connections G2 {
    M.i39.po1 -> M.i34.x0i0[0]
    i32.po1 -> M.i34.x0i1[0]
    M.N.Aai37.po1 -> M.i34.x0i0
    i32.po0 -> M.i34.x0i0[0]
    M.N.Aai37.po0 -> M.i34.x3i13[0]
  }
  connections G3 {
    K.i33.po4 -> M.i34.x0i0
    M.i34.x3o2[0] -> i32.pi2
    M.i31.po0 -> M.i34.x3i13
    M.i34.x3o27[0] -> M.i34.x3i8
  }
  connections G4 {
    M.i36.po1[2] -> M.i34.x0i1
    M.i34.x3o2 -> M.N.i38.pi2
    M.i31.po4[0] -> M.i34.x3i13
    K.i29.po1[1] -> M.i34.x0i1
    M.i36.po4[0] -> M.i34.x0i0
    M.N.i38.po1 -> M.i34.x0i0
    M.i36.po4 -> M.i34.x0i0
    K.i29.po0 -> M.i34.x0i1
    M.i40.po4 -> M.i34.x0i1
    K.i30.po4 -> M.i34.x0i0[0]
    M.i31.po4 -> M.i34.x0i0[0]
  }
  connections G5 {
    M.N.i38.po1[2] -> M.i34.x3i13[1]
    K.i29.po1 -> M.i34.x3i13
    i32.po4 -> M.i34.x3i13[0]
    M.N.i38.po4 -> M.i34.x0i1
  }
}
module M {
interface BBIf25 {
  output port x3o0: [6] K.P17
  output port x3o1: M.P19
  output port x3o2: [3] M.P21
  sync input port x3i3: [3] K.P17
  sync input port x3i4: [6] M.P18
  guarded input port x3i5: [2] M.P19
  sync input port x3i6: [3] M.P20
  sync input port x3i7: M.P20
  sync input port x3i8: [6] M.P18
  guarded input port x3i9: M.P19
  guarded input port x3i10: K.P17
  sync input port x3i11: M.P18
  output port x3o12: M.P19
  guarded input port x3i13: [2] M.P16
  output port x3o14: [6] M.P19
  output port x3o15: [2] K.P17
  output port x3o16: [3] M.P20
  guarded input port x3i17: [6] K.P17
  guarded input port x3i18: M.P21
  output port x3o19: [6] M.P20
  output port x3o20: M.P18
  guarded input port x3i21: [3] K.P17
  output port x3o22: [3] M.P19
  output port x3o23: [6] M.P19
  sync input port x3i24: [2] K.P17
  output port x3o25: [2] M.P16
  output port x3o26: [3] M.P19
  output port x3o27: [2] M.P18
  output port x3o28: [2] M.P16
  output port x3o29: M.P16
  output port x3o30: K.P17
  sync input port x3i31: [6] M.P19
  guarded input port x3i32: [6] M.P19
  sync input port x3i33: [6] M.P18
  import M.N.If22
}
}
module M {
interface If26 {
  output port x4o0: [6] K.P17
  output port x4o1: [1] M.P20
  output port x4o2: [2] K.P17
  sync input port x4i3: [2] K.P17
  output port x4o4: [2] M.P21
}
}
module M {
port P20(a0: S9, ref a1: U64, a2: I64)
}
module M {
constant c3 = 99
}
module M {
module N {
interface If24 {
  output port x2o0: M.P20
  output port x2o1: [3] M.P16
  output port x2o2: [2] M.P20
  sync input port x2i3: [2] M.P18
  output port x2o4: [6] K.P17
  guarded input port x2i5: [6] M.P19
}
}
}
module K {
instance i30: C27 base id 0x20000 queue size 10
}
module K {
constant Aac8 = 22
}
module M {
constant c1 = 3
}
module M {
dictionary constant c4 = "x"
}
module M {
port P21(ref a0: M.N.AaS11, a1: E12, a2: T7)
}
module M {
instance i36: C27 base id 0x80000 queue size 10
}
module M {
module N {
instance i38: C27 base id 0xA0000 queue size 10
}
}
module M {
module N {
instance Aai37: C27 base id 0x90000 queue size 10
}
}
module M {
constant c14 = 3
}
module M {
topology Top42 {
  instance M.i35
  instance M.N.i38
  instance K.i30
  instance K.i33
  instance i32
  instance M.N.Aai37
  connections G0 {

  }
}
}
dictionary enum E12 { K0 }
deployment topology Top46 {
  instance M.i31
  instance M.i36
  instance M.i40
  instance M.N.Aai37
  instance M.i34
  instance M.i39
  instance i32
  instance M.i35
  instance K.i29
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  event connections instance Fx.evLog
  time connections instance Fx.timeSrc
  param connections instance Fx.prmDb
  command connections instance Fx.cmdDisp
  telemetry packets PS0 {
    packet Pk0 group 1 {
      
    }
    packet Pk1 group 1 {
      
    }
    packet Pk2 group 2 {
      
    }
    packet Pk3 group 1 {
      
    }
    packet Pk4 id 8 group 1 {
      
    }
    packet Pk5 group 0 {
      
    }
    packet Pk6 group 0 {
      
    }
    packet Pk7 group 0 {
      
    }
    packet Pk8 id 16 group 3 {
      
    }
  }
  telemetry packets PS1 {
    packet Pk0 group 0 {
      
    }
  }
}
module M {
deployment topology Top44 {
  instance M.i39
  instance K.i30
  instance M.N.i38
  instance i32
  instance M.i31
  import M.Top42
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  time connections instance Fx.timeSrc
  param connections instance Fx.prmDb
  text event connections instance Fx.txtLog
  command connections instance Fx.cmdDisp
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      
    }
    packet Pk1 group 3 {
      
    }
    packet Pk2 group 0 {
      
    }
    packet Pk3 group 1 {
      
    }
    packet Pk4 id 8 group 2 {
      
    }
  } omit {
    
  }
  telemetry packets PS1 {
    packet Pk0 id 0 group 2 {
      
    }
    packet Pk1 id 2 group 3 {
      
    }
    packet Pk2 id 4 group 1 {
      
    }
    packet Pk3 id 6 group 1 {
      
    }
    packet Pk4 id 8 group 1 {
      
    }
  } omit {
    
  }
  telemetry packets PS2 {
    packet Pk0 group 0 {
      
    }
    packet Pk1 group 1 {
      
    }
    packet Pk2 id 4 group 0 {
      
    }
  } omit {
    
  }
  telemetry packets PS3 {
    packet Pk0 id 0 group 2 {
      
    }
    packet Pk1 group 3 {
      
    }
    packet Pk2 id 4 group 2 {
      
    }
    packet Pk3 id 6 group 2 {
      
    }
    packet Pk4 id 8 group 3 {
      
    }
    packet Pk5 group 0 {
      
    }
    packet Pk6 id 12 group 3 {
      
    }
    packet Pk7 id 14 group 1 {
      
    }
    packet Pk8 group 1 {
      
    }
    packet Pk9 group 0 {
      
    }
    packet Pk10 group 0 {
      
    }
    packet Pk11 id 22 group 0 {
      
    }
    packet Pk12 group 2 {
      
    }
    packet Pk13 group 2 {
      
    }
    packet Pk14 group 3 {
      
    }
    packet Pk15 id 30 group 0 {
      
    }
    packet Pk16 group 0 {
      
    }
    packet Pk17 id 34 group 1 {
      
    }
    packet Pk18 group 0 {
      
    }
    packet Pk19 id 38 group 2 {
      
    }
    packet Pk20 group 3 {
      
    }
    packet Pk21 group 2 {
      
    }
    packet Pk22 id 44 group 0 {
      
    }
    packet Pk23 id 46 group 0 {
      
    }
    packet Pk24 id 48 group 1 {
      
    }
    packet Pk25 id 50 group 0 {
      
    }
    packet Pk26 group 2 {
      
    }
    packet Pk27 id 54 group 0 {
      
    }
    packet Pk28 id 56 group 0 {
      
    }
    packet Pk29 group 0 {
      
    }
    packet Pk30 id 60 group 2 {
      
    }
    packet Pk31 group 0 {
      
    }
    packet Pk32 group 2 {
      
    }
    packet Pk33 id 66 group 2 {
      
    }
  } omit {
    
  }
  telemetry packets PS4 {
    packet Pk0 group 2 {
      
    }
    packet Pk1 id 2 group 1 {
      
    }
    packet Pk2 group 2 {
      
    }
    packet Pk3 group 0 {
      
    }
    packet Pk4 group 3 {
      
    }
    packet Pk5 id 10 group 1 {
      
    }
  } omit {
    
  }
}
}
