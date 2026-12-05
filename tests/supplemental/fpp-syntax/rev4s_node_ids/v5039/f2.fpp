module M {
type T2 = I8
}
dictionary struct S4 { f11: U32, f5: M.N.S3, f1: F64, f7: M.N.S3, f8: [3] I64, f6: U32, f9: U16, f4: I8, f0: U64, f3: U64, f2: U8, f10: U64 }
module M {
instance i21: M.C11 base id 0x80000 queue size 10
}
module M {
module N {
instance i31: K.C12 base id 0x120000
}
}
module M {
module N {
instance i45: K.C12 base id 0x200000
}
}
module K {
instance i47: K.C12 base id 0x220000
}
module M {
topology BBTop48 {
  instance Aai24
  connections G0 {
    Aai24.po14[0] -> Aai24.pi20[1]
    Aai24.po16 -> Aai24.pi9[0]
    Aai24.po16 -> Aai24.pi9[0]
    Aai24.po7[0] -> Aai24.pi15[0]
    Aai24.po10 -> Aai24.pi9
    Aai24.po26 -> Aai24.pi25
    Aai24.po0[0] -> Aai24.pi19
    Aai24.po17 -> Aai24.pi11[0]
    Aai24.po28 -> Aai24.pi15[0]
  }
  connections G1 {

  }
}
}
