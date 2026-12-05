passive component C {
  telemetry port tlmOut
  time get port timeGetOut
  telemetry T1: U32 id 1 update on change format "{x}" low { red -1, orange 0, yellow 1 } high { yellow 2, orange 3, red 4 }
  telemetry T2: F32 format "{.2f}" low { red -1.5 }
  telemetry T3: string size 4
  telemetry T4: bool
}
