enum A { X, Y }
passive component C {
  telemetry port tlmOut
  time get port timeGetOut
  telemetry Ch2: A
}
instance c: C base id 0x100
deployment topology Top { instance c }
