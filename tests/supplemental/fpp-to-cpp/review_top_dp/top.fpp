# data product ports, guarded/async product recv, connections to and from serial, state machine instances in a topology
module Fw2 { port Sched(c: U32) }
state machine SM { initial enter S
  state S }
active component Prod {
  product get port productGetOut
  product request port productRequestOut
  async product recv port productRecvIn
  product send port productSendOut
  time get port timeGetOut
  async input port run: [2] Fw2.Sched
  state machine instance sm1: SM
  state machine instance sm2: SM priority 2 block
  product record R: U32 id 1
  product container C id 2 default priority 3
}
passive component Mgr {
  sync input port productGetIn: [2] Fw.DpGet
  sync input port productRequestIn: [2] Fw.DpRequest
  output port productResponseOut: [2] Fw.DpResponse
  sync input port productSendIn: [2] Fw.DpSend
  sync input port serIn: [4] serial
  output port serOut: [4] serial
  sync input port timeIn: Fw.Time
  output port run: [4] Fw2.Sched
}
instance p1: Prod base id 0x100 queue size 4
instance p2: Prod base id 0x200 queue size 4 stack size 8 priority 1 cpu 3
instance mgr: Mgr base id 0x300
deployment topology Dp {
  instance p1
  instance p2
  instance mgr
  time connections instance mgr
  connections Dp {
    p1.productGetOut -> mgr.productGetIn
    p2.productGetOut -> mgr.productGetIn[0]
    p1.productRequestOut -> mgr.productRequestIn[1]
    p2.productRequestOut -> mgr.productRequestIn[0]
    mgr.productResponseOut[1] -> p1.productRecvIn
    mgr.productResponseOut[0] -> p2.productRecvIn
    p1.productSendOut -> mgr.productSendIn
    p2.productSendOut -> mgr.serIn[3]
    mgr.serOut[2] -> p1.run[1]
    mgr.serOut -> mgr.serIn
    mgr.run -> p2.run
    mgr.run -> p2.run
    mgr.run[3] -> p1.run[0]
  }
}
