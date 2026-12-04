module Fw {
port Cmd
port CmdReg
port CmdResponse
port PrmGet
port PrmSet}
passive component C {
command recv port a
command reg port b
command resp port c
param get port d
param set port e
 param P: U32 id 340282366920938463463374607431768211456 set opcode 340282366920938463463374607431768211456 save opcode 340282366920938463463374607431768211456+5
 param Q: U32 }
instance c: C base id 340282366920938463463374607431768211456
instance d: C base id 340282366920938463463374607431768211456 + 3
topology T { instance c
instance d }
