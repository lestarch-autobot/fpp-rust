module Fw { module CmdReg { }; port Cmd; port CmdResponse }
passive component C { command recv port c; command reg port r; command resp port rr }
