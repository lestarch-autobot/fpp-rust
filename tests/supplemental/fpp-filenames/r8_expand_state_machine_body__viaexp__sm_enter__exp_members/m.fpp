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
state machine X { action a
 signal s
 guard g
 initial enter S
 state S { on s if g do { a } enter S } }
}
module M { expand MT() }
module template WT() {}
module WM { expand WT() {
state machine U1 { initial enter M.X
 state S }
} }
