dictionary constant jz = 0
dictionary enum de_Ig: U8 { A = 1, B = 2 }
dictionary struct Ld { x: U64, y: [3] string size 3 }
dictionary array ncf = [4] U8
dictionary type Ae = F64
module M5 { dictionary constant f = 5
 module fm { dictionary array f = [2] U8 } }
dictionary constant Bd_ = "Bd_"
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
