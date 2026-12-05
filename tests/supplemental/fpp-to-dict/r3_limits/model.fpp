active component C {
  include "comp_ports.inc"
  telemetry a: U32 low { yellow 3, red 1, orange 2 } high { orange 20, yellow 10, red 30 }
  telemetry b: U32 low { orange 2, red 1 }
  telemetry c: U32 low { yellow 0 } high { yellow 2, red 1 }
  telemetry d: F64 low { orange -1, yellow 0, red -2 } high { red 1 }
  telemetry e: I32 low { red 1 }
  telemetry f: I32 high { yellow 1 }
  telemetry g: U8 id 0x10 update on change format "{x}" low { red 0 } high { red 255 }
  telemetry h: F32 format "{.3f}" high { red 1, yellow 0.5, orange 0.75 }
  product record r: U8
  product container k
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
