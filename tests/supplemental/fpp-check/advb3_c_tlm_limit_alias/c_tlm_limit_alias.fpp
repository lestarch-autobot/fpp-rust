type A = U8
passive component C {
  telemetry port tlmOut
  time get port timeGetOut
  telemetry T3: A low { red 1 } high { red 1.5 }
}
