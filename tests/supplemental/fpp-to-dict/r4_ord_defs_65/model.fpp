dictionary constant ss = 0.0
dictionary enum oCD: U8 { A = 1, B = 2 }
dictionary struct CJv { x: U8, y: [3] string size 3 }
dictionary array OBoeJDqmPENS = [4] U8
dictionary type q = string size 3
module M5 { dictionary constant k = 5
 module km { dictionary array k = [2] U8 } }
dictionary constant ViZ = 6
dictionary enum KP: U64 { A = 7, B = 8 }
dictionary struct No { x: U64, y: [3] string size 9 }
dictionary array OozCEdSjWbXv = [2] bool
dictionary type uW = U8
module M11 { dictionary constant al = 11
 module alm { dictionary array al = [2] U8 } }
dictionary constant BeqJa = true
dictionary enum kKZIBBiHWAVV: U64 { A = 13, B = 14 }
dictionary struct op { x: U8, y: [3] string size 15 }
dictionary array Jw = [4] U8
dictionary type x = string size 3
module M17 { dictionary constant MTP = 17
 module MTPm { dictionary array MTP = [2] U8 } }
dictionary constant atQersDYkiif = true
dictionary enum WT: U8 { A = 19, B = 20 }
dictionary struct LT { x: U64, y: [3] string size 21 }
dictionary array Px = [2] F32
dictionary type fYP = U8
module M23 { dictionary constant QAj = 23
 module QAjm { dictionary array QAj = [2] U8 } }
dictionary constant F = "F"
dictionary enum FOsEvGPtjMET: U64 { A = 25, B = 26 }
dictionary struct bfl { x: U64, y: [3] string size 27 }
dictionary array YwI = [4] bool
dictionary type clqUQ = bool
module M29 { dictionary constant niqRYsptzjAi = 29
 module niqRYsptzjAim { dictionary array niqRYsptzjAi = [2] U8 } }
dictionary constant YRS = 15.0
dictionary enum rPf: U8 { A = 31, B = 32 }
dictionary struct MTI { x: U8, y: [3] string size 33 }
dictionary array ro = [2] F32
dictionary type o = F64
module M35 { dictionary constant NWy = 35
 module NWym { dictionary array NWy = [2] U8 } }
dictionary constant qqkoU = -36
dictionary enum as: I16 { A = 37, B = 38 }
dictionary struct rk { x: U64, y: [3] string size 39 }
dictionary array Uz = [4] F32
dictionary type URIgR = F64
module M41 { dictionary constant er = 41
 module erm { dictionary array er = [2] U8 } }
dictionary constant A = 21.0
dictionary enum L: U64 { A = 43, B = 44 }
dictionary struct Jx { x: U8, y: [3] string size 45 }
dictionary array ndr = [2] string
dictionary type ck = string size 3
module M47 { dictionary constant UZZFkBXExVHF = 47
 module UZZFkBXExVHFm { dictionary array UZZFkBXExVHF = [2] U8 } }
dictionary constant PYVqT = 24.0
dictionary enum niP: I16 { A = 49, B = 50 }
dictionary struct Q { x: U32, y: [3] string size 51 }
dictionary array xjYWI = [4] string
dictionary type EQ = F64
module M53 { dictionary constant lZdqpCNpVWJP = 53
 module lZdqpCNpVWJPm { dictionary array lZdqpCNpVWJP = [2] U8 } }
dictionary constant f = 27.0
dictionary enum hdVmr: U8 { A = 55, B = 56 }
dictionary struct Ysd { x: U8, y: [3] string size 57 }
dictionary array WkPXP = [2] bool
dictionary type K = bool
module M59 { dictionary constant UccPeWvAsjKT = 59
 module UccPeWvAsjKTm { dictionary array UccPeWvAsjKT = [2] U8 } }
dictionary constant j = true
dictionary enum nZ: I32 { A = 61, B = 62 }
dictionary struct kIN { x: U8, y: [3] string size 63 }
dictionary array ohN = [4] bool
dictionary type AVZBM = string size 3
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
