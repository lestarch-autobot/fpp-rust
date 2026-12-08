module Fw { port DpRequest port DpResponse port DpSend port DpGet port Time(ref t: U32) }
struct R { x: U32 }
active component C {
  product request port pr
  async product recv port prc
  product send port ps
  time get port tg
  product container A id 0x10 default priority 5
  product container B
  product record R1: R id 0
  product record R2: U32 array
  product record R3: string size 4
}
