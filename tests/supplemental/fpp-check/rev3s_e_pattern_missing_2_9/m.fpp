passive component C0 {
  output port zz: Ports.P
  output port zrr: Ports.P
  output port zBBBB: Ports.P
  output port zq: Ports.P
  output port zXx: Ports.P
  output port zCc: Ports.P
  output port zkilo: Ports.P
  output port zBB: Ports.P
}
passive component C1 {
  command recv port cmdIn
  command reg port cmdRegOut
  time get port timeGetOut
  param get port prmGetOut
  telemetry port tlmOut
  output port zoO: Ports.P
  command resp port cmdResponseOut
  param set port prmSetOut
  event port eventOut
  output port zBBBB: Ports.P
}
passive component C2 {
  command recv port cmdIn
  output port zq: Ports.P
  output port zXx: Ports.P
  telemetry port tlmOut
  command reg port cmdRegOut
  text event port textEventOut
  command resp port cmdResponseOut
  output port zz: Ports.P
  output port zCc: Ports.P
  output port zBBBB: Ports.P
  time get port timeGetOut
}
passive component C3 {
  command resp port cmdResponseOut
  param get port prmGetOut
  event port eventOut
  text event port textEventOut
  output port zkilo: Ports.P
  command reg port cmdRegOut
  param set port prmSetOut
  time get port timeGetOut
  command recv port cmdIn
}
passive component C4 {
  event port eventOut
  time get port timeGetOut
  output port zq: Ports.P
  command resp port cmdResponseOut
  output port zkilo: Ports.P
  text event port textEventOut
  output port zBB: Ports.P
  command recv port cmdIn
  command reg port cmdRegOut
}
passive component C5 {
  time get port timeGetOut
  output port zq: Ports.P
  command reg port cmdRegOut
  command recv port cmdIn
  output port zkilo: Ports.P
  command resp port cmdResponseOut
}
passive component C6 {
  telemetry port tlmOut
  output port zoO: Ports.P
  output port zXx: Ports.P
  output port zkilo: Ports.P
  time get port timeGetOut
  output port zz: Ports.P
  output port zBB: Ports.P
  output port zrr: Ports.P
  output port zq: Ports.P
  output port zBBBB: Ports.P
  output port zCc: Ports.P
}
passive component C7 {
  output port zz: Ports.P
  command resp port cmdResponseOut
  output port zBB: Ports.P
  command recv port cmdIn
  command reg port cmdRegOut
  time get port timeGetOut
}
passive component C8 {
  output port zkilo: Ports.P
  output port zq: Ports.P
  param get port prmGetOut
  output port zoO: Ports.P
  param set port prmSetOut
  output port zXx: Ports.P
  command recv port cmdIn
  text event port textEventOut
  output port zCc: Ports.P
  output port zBB: Ports.P
  command reg port cmdRegOut
  command resp port cmdResponseOut
}
passive component Target {
  sync input port s0: [60] Fw.CmdResponse
  sync input port zBBBB: Ports.P
  sync input port r0: [60] Fw.CmdReg
  sync input port g0: [60] Fw.Time
  sync input port zoO: Ports.P
  sync input port zXx: Ports.P
  sync input port zCc: Ports.P
  sync input port zz: Ports.P
  sync input port zkilo: Ports.P
  sync input port e0: [60] Fw.Log
  sync input port zq: Ports.P
  sync input port zBB: Ports.P
  sync input port ps0: [60] Fw.PrmSet
  sync input port t0: [60] Fw.Tlm
  sync input port pg0: [60] Fw.PrmGet
  sync input port zrr: Ports.P
  output port o0: [60] Fw.Cmd
  sync input port x0: [60] Fw.LogText
}
instance igg: C0 base id 1000
instance iAaBB: C1 base id 2000
instance iXx: C2 base id 3000
instance iBravo: C3 base id 4000
instance iHk: C4 base id 5000
instance it1: C5 base id 6000
instance iLL: C6 base id 7000
instance ij0: C7 base id 8000
instance iww: C8 base id 9000
instance target: Target base id 99000
topology T {
  instance igg
  instance iAaBB
  instance iXx
  instance iBravo
  instance iHk
  instance it1
  instance iLL
  instance ij0
  instance iww
  instance target
  time connections instance target
  event connections instance target
  text event connections instance target
  command connections instance target
  param connections instance target
  telemetry connections instance target
}
