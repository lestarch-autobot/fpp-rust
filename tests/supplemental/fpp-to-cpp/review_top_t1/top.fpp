# Matched ports, explicit indices, unmatched, port numbering, topology ports, instance-of-topology
module Svc {
  passive component Hub {
    sync input port pingIn: [6] Svc.Ping
    output port pingOut: [6] Svc.Ping
    match pingOut with pingIn
    output port schedOut: [8] Svc.Sched
    sync input port schedIn: [8] Svc.Sched
  }
  passive component Leaf {
    sync input port pingIn: Svc.Ping
    output port pingOut: Svc.Ping
    sync input port schedIn: [2] Svc.Sched
    output port schedOut: [2] Svc.Sched
  }
}
constant bas = 0x1000
constant idx = 1 + 2
instance hub: Svc.Hub base id bas
instance l1: Svc.Leaf base id bas + 0x100
instance l2: Svc.Leaf base id bas + 0x200
instance l3: Svc.Leaf base id bas + 0x300
instance l4: Svc.Leaf base id bas + 0x400
instance l5: Svc.Leaf base id bas + 0x500
instance zz: Svc.Leaf base id 1
instance $instance: Svc.Leaf base id 0x7FFFFFFF

topology Inner {
  instance l4
  instance l5
  connections Private {
    l4.schedOut[1] -> l5.schedIn[1]
    l5.schedOut -> l4.schedIn
  }
  port pingIn = l4.pingIn
  port pingOut = l4.pingOut
  port sched = l5.schedIn
  port schedO = l5.schedOut
}

topology T {
  instance hub
  instance l1
  instance l2
  instance l3
  instance zz
  instance $instance
  instance Inner

  connections Ping {
    hub.pingOut[idx] -> l1.pingIn
    l1.pingOut -> hub.pingIn
    hub.pingOut -> l2.pingIn
    l2.pingOut -> hub.pingIn[5]
    unmatched hub.pingOut[0] -> l3.pingIn
    unmatched l3.pingOut -> hub.pingIn[0]
    hub.pingOut -> Inner.pingIn
    Inner.pingOut -> hub.pingIn
    unmatched hub.pingOut -> zz.pingIn
  }
  connections Sched {
    hub.schedOut[7] -> l1.schedIn[1]
    hub.schedOut -> l1.schedIn
    hub.schedOut -> l2.schedIn
    hub.schedOut[0] -> l2.schedIn
    hub.schedOut -> Inner.sched[0]
    hub.schedOut[2] -> Inner.sched
    Inner.schedO -> hub.schedIn[idx*2]
    l1.schedOut -> hub.schedIn
    l1.schedOut -> hub.schedIn
    $instance.schedOut[1] -> hub.schedIn[1]
    $instance.schedOut -> hub.schedIn[1]
  }
  connections Ping {
    $instance.pingOut -> zz.pingIn
  }
}
