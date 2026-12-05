module M {
dictionary type T6 = K.AaA2
}
module M {
module N {
dictionary struct S9 { f0: [1] U8, f3: [2] U64, f2: F32, f1: F32 }
}
}
module M {
dictionary struct S11 { f0: M.N.T1 }
}
module M {
port P14(a0: F32, a1: K.AaA2)
}
module M {
interface If17 {
  sync input port x0i0: M.N.P12
  guarded input port x0i1: [2] M.N.P12
  output port x0o2: M.P13
  guarded input port x0i1: [2] M.N.P12
  output port x0o3: [2] M.N.P12
  output port x0o4: [3] M.P14
  output port x0o5: [3] M.P14
}
}
module K {
interface If19 {
  output port x2o0: [6] M.P13
  output port x2o1: M.N.P12
  output port x2o2: [6] M.P14
  output port x2o3: [3] M.N.P12
  guarded input port x2i4: [2] M.P14
  sync input port x2i5: [6] M.P13
  output port x2o6: [3] M.N.P12
  sync input port x2i7: [2] M.N.P12
  guarded input port x2i8: M.N.P12
}
}
module K {
instance i27: M.C22 base id 0x10000
}
module M {
instance i31: C23 base id 0x50000
}
module M {
instance i32: M.C26 base id 0x60000 queue size 10
}
module M {
topology Top36 {
  instance i34
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  command connections instance Fx.cmdDisp
  telemetry connections instance Fx.tlmDb { i34 }
  event connections instance Fx.evLog { i34 }
  connections G0 {

  }
  connections G1 {

  }
  telemetry packets PS0 {
    packet Pk0 id 0 group 1 {
      i34.ch6
      i34.ch6
    }
    packet Pk1 group 1 {
      i34.ch2
    }
    packet Pk2 group 1 {
      
    }
    packet Pk3 group 3 {
      i34.ch2
    }
    packet Pk4 group 0 {
      i34.ch6
    }
    packet Pk5 group 2 {
      
    }
  } omit {
    i34.ch4
    i34.ch1
    i34.ch3
    i34.ch0
    i34.ch7
    i34.ch8
  }
  telemetry packets PS1 {
    packet Pk0 group 3 {
      i34.ch8
      i34.ch3
      i34.ch5
      i34.ch6
      i34.ch4
      i34.ch1
      i34.ch7
      i34.ch2
    }
  } omit {
    i34.ch0
  }
}
}
