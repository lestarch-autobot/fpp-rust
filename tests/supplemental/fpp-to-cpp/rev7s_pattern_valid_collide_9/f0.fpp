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
instance xAaAaAaAa: C base id 256
instance xAaAaAaBB: C base id 512
instance xAaAaBBAa: C base id 768
instance xAaAaBBBB: C base id 1024
instance xAaBBAaAa: C base id 1280
instance xAaBBAaBB: C base id 1536
instance xAaBBBBAa: C base id 1792
instance xAaBBBBBB: C base id 2048
instance xBBAaAaAa: C base id 2304
deployment topology T {
  instance s
  instance xAaAaAaAa
  instance xAaAaAaBB
  instance xAaAaBBAa
  instance xAaAaBBBB
  instance xAaBBAaAa
  instance xAaBBAaBB
  instance xAaBBBBAa
  instance xAaBBBBBB
  instance xBBAaAaAa
  command connections instance s
  event connections instance s
  text event connections instance s
  telemetry connections instance s
  time connections instance s
  param connections instance s
  telemetry packets Pk {
    packet P0 id 0 group 0 {
      xAaAaAaAa.T
      xAaAaAaBB.T
      xAaAaBBAa.T
      xAaAaBBBB.T
      xAaBBAaAa.T
      xAaBBAaBB.T
      xAaBBBBAa.T
      xAaBBBBBB.T
      xBBAaAaAa.T
    }
  }
}
