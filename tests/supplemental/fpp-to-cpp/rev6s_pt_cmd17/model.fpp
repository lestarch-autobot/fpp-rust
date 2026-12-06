module Fw { port Cmd
 port CmdReg
 port CmdResponse }
passive component Disp { output port cmdOut: [20] Fw.Cmd
 sync input port regIn: [20] Fw.CmdReg
 sync input port respIn: Fw.CmdResponse }
passive component C { command recv port cmdIn
 command reg port cmdRegOut
 command resp port cmdResponseOut
 sync command X }
instance disp: Disp base id 0x100
instance c0: C base id 0x1000
instance c1: C base id 0x1100
instance c2: C base id 0x1200
instance c3: C base id 0x1300
instance c4: C base id 0x1400
instance c5: C base id 0x1500
instance c6: C base id 0x1600
instance c7: C base id 0x1700
instance c8: C base id 0x1800
instance c9: C base id 0x1900
instance c10: C base id 0x1a00
instance c11: C base id 0x1b00
instance c12: C base id 0x1c00
instance c13: C base id 0x1d00
instance c14: C base id 0x1e00
instance c15: C base id 0x1f00
instance c16: C base id 0x2000
topology T {
  instance disp
  instance c0
  instance c1
  instance c2
  instance c3
  instance c4
  instance c5
  instance c6
  instance c7
  instance c8
  instance c9
  instance c10
  instance c11
  instance c12
  instance c13
  instance c14
  instance c15
  instance c16
  command connections instance disp { c16, c15, c14, c13, c12, c11, c10, c9, c8, c7, c6, c5, c4, c3, c2, c1, c0 }
}
