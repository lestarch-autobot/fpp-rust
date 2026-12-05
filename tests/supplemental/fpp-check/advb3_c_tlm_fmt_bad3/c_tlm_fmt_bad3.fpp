struct S { x: U8 }
passive component C {
  telemetry port tlmOut
  time get port timeGetOut
  telemetry T3: S format "{d}"
}
