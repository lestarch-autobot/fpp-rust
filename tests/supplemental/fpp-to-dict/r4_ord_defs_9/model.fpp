dictionary constant Nx = 67108864
dictionary enum il: I16 { A = 1, B = 2 }
dictionary struct RavGDMfvJNSc { x: U64, y: [3] string size 3 }
dictionary array ykTCU = [4] U8
dictionary type kk = string size 3
module M5 { dictionary constant d = 5
 module dm { dictionary array d = [2] U8 } }
dictionary constant i = true
dictionary enum LeX: U64 { A = 7, B = 8 }
dictionary struct yYVgs { x: U32, y: [3] string size 9 }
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
