module Fw { port Cmd
 port CmdReg
 port CmdResponse
 port Log
 port LogText
 port Tlm
 port Time
 port PrmGet
 port PrmSet
 port DpRequest
 port DpResponse
 port DpSend
 port DpGet }
type FwSizeStoreType = U16
type FwEnumStoreType = I32
type FwOpcodeType = U32
type FwChanIdType = U32
type FwEventIdType = U32
type FwPrmIdType = U32
type FwDpIdType = U32
type FwDpPriorityType = U32
type FwSizeType = U32
type FwTlmPacketizeIdType = U16
type FwIndexType = I32
type FwQueuePriorityType = U32
type FwTaskPriorityType = U32
type FwTimeBaseStoreType = U16
type FwTimeContextStoreType = U8
type FwPacketDescriptorType = U32
type FwIdType = U32
constant FW_FIXED_LENGTH_STRING_SIZE = 256
port P
passive component A {
  output port o: [35] P
  sync input port i: [35] P
  match o with i
}
passive component B { sync input port i: P
 output port o: P }
instance a: A base id 0x100
instance bBBAaBBAa: B base id 0x1000
instance b1: B base id 0x1100
instance b12: B base id 0x1200
instance b15: B base id 0x1300
instance b2: B base id 0x1400
instance bBBAaBBBB: B base id 0x1500
instance bAaBBBBBB: B base id 0x1600
instance bAaAaBBAa: B base id 0x1700
instance bBBAaAaBB: B base id 0x1800
instance b3: B base id 0x1900
instance bAaAaBBBB: B base id 0x1a00
instance b7: B base id 0x1b00
instance bBBBBBBAa: B base id 0x1c00
instance b4: B base id 0x1d00
instance bAaAaAaAa: B base id 0x1e00
instance bBBBBAaAa: B base id 0x1f00
instance b9: B base id 0x2000
instance bAaBBBBAa: B base id 0x2100
instance b11: B base id 0x2200
instance b5: B base id 0x2300
instance bAaBBAaBB: B base id 0x2400
instance bBBBBBBBB: B base id 0x2500
instance b8: B base id 0x2600
instance b13: B base id 0x2700
instance bBBAaAaAa: B base id 0x2800
instance bAaAaAaBB: B base id 0x2900
instance b16: B base id 0x2a00
instance b0: B base id 0x2b00
instance bBBBBAaBB: B base id 0x2c00
instance b14: B base id 0x2d00
instance b10: B base id 0x2e00
instance b6: B base id 0x2f00
instance bAaBBAaAa: B base id 0x3000
topology T {
  instance a
  instance bBBAaBBAa
  instance b1
  instance b12
  instance b15
  instance b2
  instance bBBAaBBBB
  instance bAaBBBBBB
  instance bAaAaBBAa
  instance bBBAaAaBB
  instance b3
  instance bAaAaBBBB
  instance b7
  instance bBBBBBBAa
  instance b4
  instance bAaAaAaAa
  instance bBBBBAaAa
  instance b9
  instance bAaBBBBAa
  instance b11
  instance b5
  instance bAaBBAaBB
  instance bBBBBBBBB
  instance b8
  instance b13
  instance bBBAaAaAa
  instance bAaAaAaBB
  instance b16
  instance b0
  instance bBBBBAaBB
  instance b14
  instance b10
  instance b6
  instance bAaBBAaAa
  connections G {
    a.o -> bBBAaBBAa.i
    a.o -> b1.i
    b1.o -> a.i
    b12.o -> a.i
    a.o -> b15.i
    a.o -> b2.i
    a.o -> bBBAaBBBB.i
    bBBAaBBBB.o -> a.i
    bAaBBBBBB.o -> a.i
    a.o -> bAaAaBBAa.i
    bAaAaBBAa.o -> a.i
    a.o -> bBBAaAaBB.i
    a.o -> b3.i
    b3.o -> a.i
    bAaAaBBBB.o -> a.i
    a.o -> b7.i
    a.o -> bBBBBBBAa.i
    bBBBBBBAa.o -> a.i
    a.o -> b4.i
    a.o -> bAaAaAaAa.i
    bAaAaAaAa.o -> a.i
    a.o -> bBBBBAaAa.i
    bBBBBAaAa.o -> a.i
    a.o -> b9.i
    b9.o -> a.i
    a.o -> bAaBBBBAa.i
    bAaBBBBAa.o -> a.i
    a.o -> b11.i
    a.o -> b5.i
    b5.o -> a.i
    a.o -> bAaBBAaBB.i
    bAaBBAaBB.o -> a.i
    a.o -> bBBBBBBBB.i
    a.o -> b8.i
    a.o -> b13.i
    b13.o -> a.i
    a.o -> bBBAaAaAa.i
    a.o -> bAaAaAaBB.i
    bAaAaAaBB.o -> a.i
    a.o -> b16.i
    b16.o -> a.i
    b0.o -> a.i
    a.o -> bBBBBAaBB.i
    bBBBBAaBB.o -> a.i
    b14.o -> a.i
    a.o -> b10.i
    b10.o -> a.i
    a.o -> b6.i
    b6.o -> a.i
    a.o -> bAaBBAaAa.i
    bAaBBAaAa.o -> a.i
  }
}
