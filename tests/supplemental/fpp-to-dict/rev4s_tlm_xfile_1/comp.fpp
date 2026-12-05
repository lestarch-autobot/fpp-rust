passive component C {
  telemetry port tlmOut
  time get port timeGetOut
  telemetry a: T.A1
  telemetry b: T.S
  telemetry c: T.Arr
  telemetry d: T.E
  telemetry e: T.Arr2
  telemetry f: T.A3
  telemetry h: string size 3
  telemetry i: T.A2
  telemetry j: U32
  telemetry k: T.S
}
passive component D {
  telemetry port tlmOut
  time get port timeGetOut
  telemetry a: T.A1 id 0x10
  telemetry b: T.Arr2
  telemetry c: T.E
}
