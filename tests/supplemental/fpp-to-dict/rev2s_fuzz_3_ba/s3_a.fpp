dictionary type BBAa0 = string size 7
module E {}
@ ann
@ ann2
constant q3 = [ 1 , 2 ] @< post
constant q = (((1)))
struct AaAaBBBB1 { x: I16, y: F32 }
dictionary type N2 = U8

port P(a: U32)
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
