module Fw { port Time
  port Tlm
  port Cmd
  port CmdReg
  port CmdResponse
  port Log
  port LogText
  port PrmGet
  port PrmSet
  port DpSend
  port DpRequest
  port DpResponse
  port DpGet
}
port okPort
interface OkIface { sync input port okIn: [2] okPort }
state machine OkSm
passive component OkComp { import OkIface
  output port okOut: [2] okPort
  time get port timeGetOut
  telemetry port tlmOut
  telemetry t: U32
}
instance okInst: OkComp base id 0x9000
instance okInst2: OkComp base id 0xA000
module template MT() {
active component XC { state machine X }
}
module M { expand MT() }
module template WT() {}
module WM { expand WT() {
passive component U1 { time get port tg
 telemetry port to
 event port eo
 text event port teo
 command recv port ci
 command reg port cr
 command resp port co
 param get port pg
 param set port ps
 product send port dps
 type U2 = M.XC.X }
} }
