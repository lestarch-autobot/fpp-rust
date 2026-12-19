module M {
  port P
  passive component C {
    sync input port pin: [2] P
    output port pret: [2] P
    output port pout: [2] P
    output port pcancel: [2] P
    match pin with pret
    match pout with pcancel
    telemetry T: U32
    time get port timeGetOut
    telemetry port tlmOut
  }
  instance $health: C base id 0x100
  instance plain: C base id 0x200
  deployment topology Top {
    instance $health
    instance plain
    telemetry packets Pk {
      packet P1 id 0 group 1 {
        $health.T
        plain.T
      }
    }
  }
}
