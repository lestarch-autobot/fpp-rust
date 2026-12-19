module Fw { port Tlm
 port Time }
port P
passive component C {
  sync input port run: P
  telemetry port tlmOut
  time get port timeGetOut
  telemetry T: U32
}
instance $health: C base id 0x100
instance plain: C base id 0x200
topology Top {
  instance $health
  instance plain
  port a = plain.run
  port b = $health.run
  telemetry packets Pk {
    packet One id 1 group 1 {
      plain.T
      $health.T
    }
  }
}
