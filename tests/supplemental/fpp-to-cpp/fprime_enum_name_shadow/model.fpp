@ From the F Prime build (Svc/CmdDispatcher): formal parameters and members
@ with the names of the enumerations of the component base class
passive component EnumNameShadow {

  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut

  sync command C(Opcode: U32, EventId: U32, ChannelId: U32, ParamId: U32)

  event E(Opcode: FwOpcodeType, EventId: U32, ChannelId: U32, ParamId: U32) \
    severity activity high \
    format "{} {} {} {}"

  telemetry Opcode: U32

  telemetry ChannelId: U32

  param ParamId: U32

  param EventId: U32

}
