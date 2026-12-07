dictionary constant L = "L"
dictionary enum ixM: U8 { A = 1, B = 2 }
dictionary struct OL { x: U64, y: [3] string size 3 }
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
