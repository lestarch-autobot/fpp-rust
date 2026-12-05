enum E { A }
passive component C {
  telemetry port tlmOut
  time get port timeGetOut
  telemetry T3: E low { red 1 }
}
