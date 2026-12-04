module Fw {
port Cmd
port CmdReg
port CmdResponse }
passive component C {
command recv port a
command reg port b
command resp port c
 sync command X opcode 340282366920938463463374607431768211456
 sync command Y 
 sync command Z opcode 340282366920938463463374607431768211456 + 1 }
