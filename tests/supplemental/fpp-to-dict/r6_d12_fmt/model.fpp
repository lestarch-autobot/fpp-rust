array A = [2] F32 format "{.2f} m/s {{"
struct S { a: U32 format "{x}", b: U32 format "{o}", c: F32 format "{e}", d: U8 format "{c}", e: F64 format "{g}", f: U32 format "é {} \"" }
active component C {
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
  async product recv port productRecvIn
  product send port productSendOut
telemetry I: S
telemetry J: A
telemetry K: F32 format "{.10f}%"
telemetry L: U32 format "{d}"
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
