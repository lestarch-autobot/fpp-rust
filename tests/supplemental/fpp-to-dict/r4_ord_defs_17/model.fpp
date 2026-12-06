dictionary constant AZt = 0
dictionary enum sl: I16 { A = 1, B = 2 }
dictionary struct TTIQrhbpy_VA { x: U32, y: [3] string size 3 }
dictionary array GZ = [4] bool
dictionary type ziJdi = string size 3
module M5 { dictionary constant YmjTIJZRnvIh = 5
 module YmjTIJZRnvIhm { dictionary array YmjTIJZRnvIh = [2] U8 } }
dictionary constant OetAf = -6
dictionary enum EOM: U64 { A = 7, B = 8 }
dictionary struct R { x: U8, y: [3] string size 9 }
dictionary array A_GvbBxKdWVw = [2] bool
dictionary type E = string size 3
module M11 { dictionary constant LX = 11
 module LXm { dictionary array LX = [2] U8 } }
dictionary constant z = 12
dictionary enum h: U64 { A = 13, B = 14 }
dictionary struct npH { x: U8, y: [3] string size 15 }
dictionary array dr = [4] string
dictionary type Y = string size 3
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
