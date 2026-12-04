module Fw { port Cmd
 port CmdReg
 port CmdResponse }
state machine S { initial enter A
 state A
 state B }
active component C { command recv port cmdIn
 command reg port cmdRegOut
 command resp port cmdResponseOut
 state machine T { initial enter A
  state A { initial enter X
   state X }
 }
 state machine instance s: S
 state machine instance t: T
 async command X
 sync command Y }
instance i0: C base id 256 queue size 10 stack size 1024 priority 1
instance i1: C base id 512 queue size 10 stack size 1024 priority 1
instance i2: C base id 768 queue size 10 stack size 1024 priority 1
instance i3: C base id 256 queue size 10 stack size 1024 priority 1
instance i4: C base id 512 queue size 10 stack size 1024 priority 1
instance i5: C base id 768 queue size 10 stack size 1024 priority 1
instance i6: C base id 256 queue size 10 stack size 1024 priority 1
instance i7: C base id 512 queue size 10 stack size 1024 priority 1
instance i8: C base id 768 queue size 10 stack size 1024 priority 1
instance i9: C base id 256 queue size 10 stack size 1024 priority 1
