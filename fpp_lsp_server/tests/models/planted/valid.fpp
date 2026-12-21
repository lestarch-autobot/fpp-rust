module ZzPlanted {

  constant zz = 1
  constant zy = zz
  type T
  port P

  passive component C {
    sync input port pin: [2] P
    output port pout: [2] P
    output port other: P
    match pin with pout
    time get port timeGetOut
    telemetry port tlmOut
    telemetry ch: U32
  }

}
