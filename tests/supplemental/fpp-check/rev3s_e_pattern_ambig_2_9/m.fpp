passive component C0 {
  param get port prmGetOut
  telemetry port tlmOut
  event port eventOut
  output port zCc: Ports.P
  command recv port cmdIn
  output port zq: Ports.P
  command reg port cmdRegOut
  output port zkilo: Ports.P
  command resp port cmdResponseOut
  param set port prmSetOut
  output port zz: Ports.P
  text event port textEventOut
  time get port timeGetOut
}
passive component C1 {
  command recv port cmdIn
  command reg port cmdRegOut
  time get port timeGetOut
  output port zq: Ports.P
  telemetry port tlmOut
  event port eventOut
  text event port textEventOut
  param get port prmGetOut
  command resp port cmdResponseOut
  output port zrr: Ports.P
  param set port prmSetOut
}
passive component C2 {
  command recv port cmdIn
  command reg port cmdRegOut
  output port zoO: Ports.P
  command resp port cmdResponseOut
  text event port textEventOut
  output port zBBBB: Ports.P
  output port zCc: Ports.P
  time get port timeGetOut
  output port zrr: Ports.P
  telemetry port tlmOut
  param get port prmGetOut
  event port eventOut
  param set port prmSetOut
  output port zz: Ports.P
}
passive component C3 {
  command recv port cmdIn
  output port zz: Ports.P
  param get port prmGetOut
  event port eventOut
  command reg port cmdRegOut
  time get port timeGetOut
  command resp port cmdResponseOut
  text event port textEventOut
  output port zXx: Ports.P
  output port zrr: Ports.P
  output port zBB: Ports.P
  param set port prmSetOut
  output port zBBBB: Ports.P
  output port zoO: Ports.P
  telemetry port tlmOut
  output port zCc: Ports.P
}
passive component C4 {
  output port zoO: Ports.P
  output port zXx: Ports.P
  time get port timeGetOut
  output port zBBBB: Ports.P
  command reg port cmdRegOut
  output port zBB: Ports.P
  command resp port cmdResponseOut
  param set port prmSetOut
  output port zrr: Ports.P
  text event port textEventOut
  command recv port cmdIn
  output port zkilo: Ports.P
  output port zz: Ports.P
  output port zCc: Ports.P
  output port zq: Ports.P
  telemetry port tlmOut
  event port eventOut
  param get port prmGetOut
}
passive component C5 {
  output port zBB: Ports.P
  event port eventOut
  text event port textEventOut
  telemetry port tlmOut
  command resp port cmdResponseOut
  param get port prmGetOut
  time get port timeGetOut
  param set port prmSetOut
  command recv port cmdIn
  command reg port cmdRegOut
}
passive component C6 {
  output port zkilo: Ports.P
  telemetry port tlmOut
  param get port prmGetOut
  command resp port cmdResponseOut
  time get port timeGetOut
  param set port prmSetOut
  command reg port cmdRegOut
  event port eventOut
  command recv port cmdIn
  output port zq: Ports.P
  text event port textEventOut
}
passive component C7 {
  time get port timeGetOut
  command resp port cmdResponseOut
  output port zoO: Ports.P
  event port eventOut
  command reg port cmdRegOut
  output port zkilo: Ports.P
  output port zz: Ports.P
  text event port textEventOut
  telemetry port tlmOut
  command recv port cmdIn
  output port zrr: Ports.P
  param set port prmSetOut
  param get port prmGetOut
}
passive component C8 {
  command recv port cmdIn
  command reg port cmdRegOut
  event port eventOut
  telemetry port tlmOut
  output port zXx: Ports.P
  output port zkilo: Ports.P
  output port zCc: Ports.P
  command resp port cmdResponseOut
  time get port timeGetOut
  param set port prmSetOut
  param get port prmGetOut
  text event port textEventOut
  output port zq: Ports.P
  output port zBB: Ports.P
}
passive component Target {
  sync input port g0: [60] Fw.Time
  sync input port g2: [60] Fw.Time
  sync input port ps2: [60] Fw.PrmSet
  sync input port t0: [60] Fw.Tlm
  sync input port pg2: [60] Fw.PrmGet
  output port o0: [60] Fw.Cmd
  sync input port pg1: [60] Fw.PrmGet
  sync input port t1: [60] Fw.Tlm
  output port o2: [60] Fw.Cmd
  sync input port zBBBB: Ports.P
  sync input port zXx: Ports.P
  sync input port t2: [60] Fw.Tlm
  sync input port ps0: [60] Fw.PrmSet
  sync input port zCc: Ports.P
  sync input port e0: [60] Fw.Log
  sync input port pg0: [60] Fw.PrmGet
  sync input port s2: [60] Fw.CmdResponse
  sync input port s0: [60] Fw.CmdResponse
  sync input port zz: Ports.P
  sync input port zBB: Ports.P
  sync input port zkilo: Ports.P
  sync input port zoO: Ports.P
  sync input port zq: Ports.P
  sync input port r2: [60] Fw.CmdReg
  sync input port ps1: [60] Fw.PrmSet
  sync input port g1: [60] Fw.Time
  output port o1: [60] Fw.Cmd
  sync input port zrr: Ports.P
  sync input port s1: [60] Fw.CmdResponse
  sync input port r1: [60] Fw.CmdReg
  sync input port r0: [60] Fw.CmdReg
  sync input port x0: [60] Fw.LogText
}
instance ikilo: C0 base id 1000
instance iHk: C1 base id 2000
instance iCc: C2 base id 3000
instance if_x: C3 base id 4000
instance ipp: C4 base id 5000
instance idd: C5 base id 6000
instance iAaBB: C6 base id 7000
instance ialpha: C7 base id 8000
instance iDq: C8 base id 9000
instance target: Target base id 99000
topology T {
  instance ikilo
  instance iHk
  instance iCc
  instance if_x
  instance ipp
  instance idd
  instance iAaBB
  instance ialpha
  instance iDq
  instance target
  telemetry connections instance target
  time connections instance target
  text event connections instance target
  param connections instance target
  command connections instance target
  event connections instance target
}
