dictionary constant kOo = true
dictionary enum rEPIHlPNGuRH: U8 { A = 1, B = 2 }
dictionary struct Cs { x: U32, y: [3] string size 3 }
dictionary array OetAt = [4] U8
dictionary type FdV = U8
module M5 { dictionary constant VRB = 5
 module VRBm { dictionary array VRB = [2] U8 } }
dictionary constant ruJWRphdusne = -6
dictionary enum xhPuX: I16 { A = 7, B = 8 }
dictionary struct G { x: U8, y: [3] string size 9 }
dictionary array ua = [2] U8
dictionary type HQ = U8
module M11 { dictionary constant Jz = 11
 module Jzm { dictionary array Jz = [2] U8 } }
dictionary constant lR = "lR"
dictionary enum OV: U64 { A = 13, B = 14 }
dictionary struct Jhejf { x: U8, y: [3] string size 15 }
dictionary array Z = [4] F32
dictionary type ad = bool
module M17 { dictionary constant rw = 17
 module rwm { dictionary array rw = [2] U8 } }
dictionary constant m = 18
dictionary enum PyDME: I16 { A = 19, B = 20 }
dictionary struct wLIDYtFeaEyy { x: U64, y: [3] string size 21 }
dictionary array XxhQpaIOCUuS = [2] U8
dictionary type kFUNEcSfMUsD = U8
module M23 { dictionary constant BG = 23
 module BGm { dictionary array BG = [2] U8 } }
dictionary constant qE = "qE"
dictionary enum WEy: I16 { A = 25, B = 26 }
dictionary struct W { x: U8, y: [3] string size 27 }
dictionary array uZ = [4] bool
dictionary type kg = string size 3
module M29 { dictionary constant Ns = 29
 module Nsm { dictionary array Ns = [2] U8 } }
dictionary constant lWU = 2048
dictionary enum BB: I32 { A = 31, B = 32 }
dictionary struct vPxWLQGcVOUa { x: U32, y: [3] string size 33 }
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
