module Fw { port Cmd
 port CmdReg
 port CmdResponse }
passive component C { command recv port cmdIn
 command reg port cmdRegOut
 command resp port cmdResponseOut
 sync command X
 sync command Y }
instance i0: C base id 768
instance i1: C base id 512
instance i2: C base id 768
instance i3: C base id 512
instance i4: C base id 768
