type Abs
 array AbsA = [2] Abs
struct AS { a: Abs }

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

  telemetry t0: U8
  telemetry t1: U16
  telemetry t2: U32
  telemetry t3: U64
  telemetry t4: I8
  telemetry t5: I16
  telemetry t6: I32
  telemetry t7: I64
  telemetry t8: F32
  telemetry t9: F64
  telemetry t10: bool
  telemetry t11: string
  telemetry t12: string size 1
  telemetry t13: string size 0x7FFFFFFF
  telemetry t14: string size STRING_SIZE * 2
}
instance c: C base id 0x100
deployment topology T {
  instance c

}
