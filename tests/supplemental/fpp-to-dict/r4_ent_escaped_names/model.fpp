dictionary constant $constant = 1
 module $module { dictionary enum $enum { $type } }
passive component C {

  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut

  telemetry $telemetry: U8
  sync command $opcode($id: U8)

}
instance $instance: C base id 0x100
deployment topology T {
  instance $instance

}
