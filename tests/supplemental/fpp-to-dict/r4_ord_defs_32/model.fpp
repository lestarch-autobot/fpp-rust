dictionary constant n = 0.0
dictionary enum t: U8 { A = 1, B = 2 }
dictionary struct pFbUc { x: U16, y: [3] string size 3 }
dictionary array u = [4] F32
dictionary type vdH = string size 3
module M5 { dictionary constant ExMaI = 5
 module ExMaIm { dictionary array ExMaI = [2] U8 } }
dictionary constant YiHaFUXmsmCf = 2305843009213693952
dictionary enum hc: U64 { A = 7, B = 8 }
dictionary struct hUk { x: U64, y: [3] string size 9 }
dictionary array bB = [2] U8
dictionary type wok = U8
module M11 { dictionary constant tU = 11
 module tUm { dictionary array tU = [2] U8 } }
dictionary constant kI = 12
dictionary enum vf: U8 { A = 13, B = 14 }
dictionary struct Q { x: U16, y: [3] string size 15 }
dictionary array sB = [4] bool
dictionary type eYEa_ = bool
module M17 { dictionary constant S = 17
 module Sm { dictionary array S = [2] U8 } }
dictionary constant d = 18
dictionary enum dJ: I32 { A = 19, B = 20 }
dictionary struct jy { x: U32, y: [3] string size 21 }
dictionary array m = [2] F32
dictionary type cFa = F64
module M23 { dictionary constant HSu = 23
 module HSum { dictionary array HSu = [2] U8 } }
dictionary constant FE = "FE"
dictionary enum pNuHKGooyyLU: I32 { A = 25, B = 26 }
dictionary struct mG { x: U8, y: [3] string size 27 }
dictionary array M = [4] string
dictionary type paF = U8
module M29 { dictionary constant g = 29
 module gm { dictionary array g = [2] U8 } }
dictionary constant L = true
dictionary enum kXuXAoDzfuBk: U64 { A = 31, B = 32 }
passive component C {

  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut


}
instance c: C base id 0x100
deployment topology T {
  instance c

}
