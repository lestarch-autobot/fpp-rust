dictionary constant EE = 0
dictionary enum Ao: I32 { A = 1, B = 2 }
dictionary struct aA { x: U16, y: [3] string size 3 }
dictionary array QTqpOoast_vQ = [4] bool
dictionary type V = string size 3
module M5 { dictionary constant tbY = 5
 module tbYm { dictionary array tbY = [2] U8 } }
dictionary constant M = true
dictionary enum bj: I32 { A = 7, B = 8 }
dictionary struct MQObDDMOTsoY { x: U8, y: [3] string size 9 }
dictionary array xq = [2] F32
dictionary type Yf = bool
module M11 { dictionary constant FB = 11
 module FBm { dictionary array FB = [2] U8 } }
dictionary constant PlK = true
dictionary enum Lc: I32 { A = 13, B = 14 }
dictionary struct fY { x: U8, y: [3] string size 15 }
dictionary array H = [4] string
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
