dictionary constant Kqa0Y0 = 0
enum Eqb0 { caaa0 }
struct Sb000 { mX_a90: F32 }
array A_Xb00 = [4] Sb000
type T_0 = A_Xb00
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
  product get port productGetOut
  product request port productRequestOut
  product send port productSendOut
  sync product recv port productRecvIn
  sync command C_0(a: Sb000) opcode 45312
  event EvbcYbZ0(a: Sb000) severity activity low id 30261 format "{}"
  telemetry Tl9_9XYY0: Sb000 id 88716
  product record R09_qa0: Sb000 id 28677
  product container CoX__c0 id 99739
  param P9Zb0: U32 id 60242 set opcode 200000 save opcode 200001
}
instance i9bc90: C base id 3440000000
deployment topology T {
  instance i9bc90
  telemetry packets PSZ0a00 {
  } omit { i9bc90.Tl9_9XYY0
 }
}
