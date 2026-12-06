dictionary constant x = 16384
dictionary enum im: U64 { A = 1, B = 2 }
dictionary struct cfipZ { x: U8, y: [3] string size 3 }
dictionary array nzP = [4] U8
dictionary type D = bool
module M5 { dictionary constant Dy = 5
 module Dym { dictionary array Dy = [2] U8 } }
dictionary constant Km = 6
dictionary enum zfFoWbSrHAEy: U8 { A = 7, B = 8 }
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
