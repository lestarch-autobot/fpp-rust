# valid: command, event, telemetry, time, param patterns over every instance
passive component C {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  telemetry port tlmOut
  time get port timeGetOut
  param get port prmGetOut
  param set port prmSetOut
  telemetry T: U32
  sync command K
  event E severity activity high format "e"
  param R: U32 default 1
}
passive component S {
  sync input port timeIn: [50] Fw.Time
  sync input port logIn: [50] Fw.Log
  sync input port textIn: [50] Fw.LogText
  sync input port tlmIn: [50] Fw.Tlm
  sync input port regIn: [50] Fw.CmdReg
  output port cmdOut: [50] Fw.Cmd
  sync input port respIn: [50] Fw.CmdResponse
  sync input port getIn: [50] Fw.PrmGet
  sync input port setIn: [50] Fw.PrmSet
}
instance s: S base id 0x10
instance xAaAaAa: C base id 256
instance q4_long_name_for_ordering: C base id 512
instance q6_long_name_for_ordering: C base id 768
instance q7_long_name_for_ordering: C base id 1024
instance q3_long_name_for_ordering: C base id 1280
instance xBBAaAa: C base id 1536
instance xBBAaBB: C base id 1792
instance q5_long_name_for_ordering: C base id 2048
instance xBBBBAa: C base id 2304
instance xBBBBBB: C base id 2560
instance q2_long_name_for_ordering: C base id 2816
instance q0_long_name_for_ordering: C base id 3072
instance q1_long_name_for_ordering: C base id 3328
instance q8_long_name_for_ordering: C base id 3584
instance xAaAaBB: C base id 3840
instance xAaBBBB: C base id 4096
instance xAaBBAa: C base id 4352
deployment topology T {
  instance s
  instance xAaAaAa
  instance q4_long_name_for_ordering
  instance q6_long_name_for_ordering
  instance q7_long_name_for_ordering
  instance q3_long_name_for_ordering
  instance xBBAaAa
  instance xBBAaBB
  instance q5_long_name_for_ordering
  instance xBBBBAa
  instance xBBBBBB
  instance q2_long_name_for_ordering
  instance q0_long_name_for_ordering
  instance q1_long_name_for_ordering
  instance q8_long_name_for_ordering
  instance xAaAaBB
  instance xAaBBBB
  instance xAaBBAa
  command connections instance s
  event connections instance s
  text event connections instance s
  telemetry connections instance s
  time connections instance s
  param connections instance s
  telemetry packets Pk {
    packet P0 id 0 group 0 {
      xAaAaAa.T
      q4_long_name_for_ordering.T
      q6_long_name_for_ordering.T
      q7_long_name_for_ordering.T
      q3_long_name_for_ordering.T
      xBBAaAa.T
      xBBAaBB.T
      q5_long_name_for_ordering.T
      xBBBBAa.T
      xBBBBBB.T
      q2_long_name_for_ordering.T
      q0_long_name_for_ordering.T
      q1_long_name_for_ordering.T
      q8_long_name_for_ordering.T
      xAaAaBB.T
      xAaBBBB.T
      xAaBBAa.T
    }
  }
}
