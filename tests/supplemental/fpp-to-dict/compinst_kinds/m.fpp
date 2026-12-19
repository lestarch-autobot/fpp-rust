module K {
  @ An active component with every kind of dictionary entry
  active component Act {
    async input port schedIn: Svc.Sched
    command recv port cmdIn
    command reg port cmdRegOut
    command resp port cmdResponseOut
    event port eventOut
    text event port textEventOut
    time get port timeGetOut
    telemetry port tlmOut
    param get port prmGetOut
    param set port prmSetOut
    product get port productGetOut
    product request port productRequestOut
    async product recv port productRecvIn
    product send port productSendOut
    async command C(a: U32) opcode 1
    event E(a: U8) severity activity high id 2 format "a is {}"
    telemetry T: F32 id 3
    param P: U16 default 4 id 5
    product record R: U32 id 6
    product container Ct id 7
  }
  @ A queued component
  queued component Que {
    async input port schedIn: Svc.Sched
    sync input port pIn: Ports.P
    command recv port cmdIn
    command reg port cmdRegOut
    command resp port cmdResponseOut
    guarded command G
    sync command S opcode 0x10
  }
  @ A passive component
  passive component Pas {
    sync input port pIn: Ports.P
    telemetry port tlmOut
    time get port timeGetOut
    telemetry T: U32
  }
  @ A passive component with nothing in it
  passive component Bare {}
}
instance act: K.Act base id 0x1000 \
  queue size 10 stack size 4096 priority 30 cpu 1
instance que: K.Que base id 0x2000 queue size 5
instance pas: K.Pas base id 0x3000
instance bare: K.Bare base id 0x4000
@ An instance with code and a file
instance act2: K.Act base id 0x5000 \
  type "Other::Act" at "Act.hpp" \
  queue size 10 stack size 4096 priority 31 \
  {
    phase 0 """
    setup();
    """
  }
deployment topology D {
  instance act2
  instance bare
  instance pas
  instance que
  instance act
}
