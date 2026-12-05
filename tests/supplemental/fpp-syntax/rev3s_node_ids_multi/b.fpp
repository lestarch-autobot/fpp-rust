constant b = a
passive component C { sync input port p: [b] serial; output port q: P priority 3; internal port ip(a: U8) priority 1 assert
  match q with p
  telemetry t: U32 id 1 update on change format "{}" low { red 1, orange 2 } high { yellow 3 }
  param pp: F32 default 1.0 id 2 set opcode 3 save opcode 4; external param e: U8
  product record r: U32 array id 1; product container c id 2 default priority 3
  state machine instance m: S priority 1 drop
}
