module M {
  struct S { x: U32, y: U32 }
  port P
  passive component C {
    sync input port pin: P
    output port pout: P
    output port pout2: P
    match pout with pin
    telemetry T: U32
    telemetry T2: S
    param Q: S default { x = 1, y = 2 }
    param set port prmSetOut
    param get port prmGetOut
    command recv port cmdIn
    command reg port cmdRegOut
    command resp port cmdResponseOut
    time get port timeGetOut
    telemetry port tlmOut
  }
  instance c1: C base id 0x100
  instance c2: C base id 0x200
  constant k = { x = 3, y = 4 }
  topology Sub {
    instance c1
    port sp = c1.pin
  }
  deployment topology Top {
    import Sub
    instance c2
    connections A {
      c2.pout -> Sub.sp
    }
    telemetry packets Pk {
      packet P1 id 0 group 1 {
        c1.T
        M.c2.T
      }
    } omit {
      c1.T2
      c2.T2
    }
  }
}
