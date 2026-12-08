module Fw {
  port Cmd(opCode: FwOpcodeType, cmdSeq: U32, ref args: Fw.CmdArgBuffer)
  port CmdReg(opCode: FwOpcodeType)
  port CmdResponse(opCode: FwOpcodeType, cmdSeq: U32, response: Fw.CmdResponse)
  port Log(id: FwEventIdType, ref timeTag: Fw.Time, severity: Fw.LogSeverity, ref args: Fw.LogBuffer)
  port LogText(id: FwEventIdType, ref timeTag: Fw.Time, severity: Fw.LogSeverity, ref text: Fw.TextLogString)
  port Time(ref time: Fw.Time)
  port Tlm(id: FwChanIdType, ref timeTag: Fw.Time, ref val: Fw.TlmBuffer)
  port PrmGet(id: FwPrmIdType, ref val: Fw.ParamBuffer) -> Fw.ParamValid
  port PrmSet(id: FwPrmIdType, ref val: Fw.ParamBuffer)
  type CmdArgBuffer
  type LogBuffer
  type TlmBuffer
  type ParamBuffer
  type Time
  type TextLogString
  enum CmdResponse { OK }
  enum LogSeverity { A }
  enum ParamValid { V }
}
type FwOpcodeType = U32
type FwEventIdType = U32
type FwChanIdType = U32
type FwPrmIdType = U32
module Ünï {
}
module M {
  enum E : U8 { A = 0x10, B = 0x20 } default B
  struct S { a: [3] E, b: string size 7, c: F32 format "{.2f}" }
  array Arr = [2] S
  port P(a: U32, ref s: S, e: E, str: string size 3) -> Arr
  @ comp "quoted" \ back
  active component C {
    async input port pIn: [3] P priority 10 drop
    sync input port pSync: P
    guarded input port pG: P
    output port pOut: [2] P
    command recv port cmdIn
    command reg port cmdRegOut
    command resp port cmdResponseOut
    event port logOut
    text event port logTextOut
    time get port timeGetOut
    telemetry port tlmOut
    param get port prmGetOut
    param set port prmSetOut
    async command CMD_A(a: U32, s: string size 40, e: E, arr: Arr) opcode 0x10 priority 3 block
    sync command CMD_B
    guarded command CMD_C(f: F64) opcode 0xFFFFFFFF
    event Ev1(a: U32, s: string size 5, e: E) severity activity high id 0x00 format "A {} \"{}\" {} {{literal}}" throttle 5
    event Ev2 severity fatal format "fatal %"
    event Ev3(x: F32, y: I64) severity warning low format "{.3f} {x}" throttle 10 every {seconds=1,useconds=500000}
    telemetry T1: U32 id 0x100 update on change format "{} units" low { red -1, orange 0, yellow 1 } high { yellow 10, orange 11, red 12 }
    telemetry T2: S
    telemetry T3: string size 10 update always
    param P1: U32 default 0xFFFFFFFF id 0x00 set opcode 0x80 save opcode 0x81
    param P2: S
    external param P3: Arr default [ { a = [E.A, E.A, E.B], b = "é", c = 1.5 }, { a = [E.A, E.A, E.B], b = "", c = -0.0 } ]
    internal port ip(a: U32, s: S) priority 1 assert
    match pIn with pOut
  }
}
