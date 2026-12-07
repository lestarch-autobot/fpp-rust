dictionary constant t = true
dictionary enum U: U64 { A = 1, B = 2 }
dictionary struct Ej { x: U8, y: [3] string size 3 }
dictionary array e = [4] F32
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
