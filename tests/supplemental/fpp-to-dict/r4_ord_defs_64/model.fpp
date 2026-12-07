dictionary constant hO = true
dictionary enum zIR: I32 { A = 1, B = 2 }
dictionary struct n { x: U64, y: [3] string size 3 }
dictionary array TZ = [4] string
dictionary type ZWmS_ = U8
module M5 { dictionary constant PjfACmUbfzRa = 5
 module PjfACmUbfzRam { dictionary array PjfACmUbfzRa = [2] U8 } }
dictionary constant l = true
dictionary enum L: U64 { A = 7, B = 8 }
dictionary struct oI { x: U8, y: [3] string size 9 }
dictionary array f = [2] F32
dictionary type bXDznsViJBwG = F64
module M11 { dictionary constant Vx = 11
 module Vxm { dictionary array Vx = [2] U8 } }
dictionary constant FHlda = true
dictionary enum D: U8 { A = 13, B = 14 }
dictionary struct d { x: U64, y: [3] string size 15 }
dictionary array rnRpY = [4] F32
dictionary type U = bool
module M17 { dictionary constant thktoPKRpPpj = 17
 module thktoPKRpPpjm { dictionary array thktoPKRpPpj = [2] U8 } }
dictionary constant qBC = 256
dictionary enum Tx: U8 { A = 19, B = 20 }
dictionary struct r { x: U32, y: [3] string size 21 }
dictionary array t = [2] F32
dictionary type i = F64
module M23 { dictionary constant h = 23
 module hm { dictionary array h = [2] U8 } }
dictionary constant G = "G"
dictionary enum k: U64 { A = 25, B = 26 }
dictionary struct Jq { x: U16, y: [3] string size 27 }
dictionary array BYEcRFuSGTcd = [4] bool
dictionary type SIuRj = F64
module M29 { dictionary constant WUWgGvtNGiz_ = 29
 module WUWgGvtNGiz_m { dictionary array WUWgGvtNGiz_ = [2] U8 } }
dictionary constant xi = 30
dictionary enum Aa: U64 { A = 31, B = 32 }
dictionary struct atQON { x: U8, y: [3] string size 33 }
dictionary array kylXHSoErKCf = [2] U8
dictionary type tq = bool
module M35 { dictionary constant B = 35
 module Bm { dictionary array B = [2] U8 } }
dictionary constant VP = true
dictionary enum W: U64 { A = 37, B = 38 }
dictionary struct E { x: U16, y: [3] string size 39 }
dictionary array xVFgc = [4] string
dictionary type YQG = bool
module M41 { dictionary constant b = 41
 module bm { dictionary array b = [2] U8 } }
dictionary constant MVGMh = "MVGMh"
dictionary enum yh: U64 { A = 43, B = 44 }
dictionary struct kH { x: U64, y: [3] string size 45 }
dictionary array jswKh = [2] bool
dictionary type Q = U8
module M47 { dictionary constant v = 47
 module vm { dictionary array v = [2] U8 } }
dictionary constant j = "j"
dictionary enum u: I32 { A = 49, B = 50 }
dictionary struct rBV { x: U64, y: [3] string size 51 }
dictionary array WDv = [4] F32
dictionary type nvq = string size 3
module M53 { dictionary constant PknPW = 53
 module PknPWm { dictionary array PknPW = [2] U8 } }
dictionary constant sIzrt = 295147905179352825856
dictionary enum O: U64 { A = 55, B = 56 }
dictionary struct rZ { x: U8, y: [3] string size 57 }
dictionary array Hw = [2] U8
dictionary type X = U8
module M59 { dictionary constant w = 59
 module wm { dictionary array w = [2] U8 } }
dictionary constant qy = -60
dictionary enum eD: U8 { A = 61, B = 62 }
dictionary struct cJ { x: U64, y: [3] string size 63 }
dictionary array HJj = [4] string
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
