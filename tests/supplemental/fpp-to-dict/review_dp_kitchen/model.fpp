constant N = 3
module M {
  @ line one
  @ line two
  @
  @ after blank
  enum Color: U16 { RED = 1, GREEN = N * 2 @< post1
    @< post2
    BLUE = 0xFFFF } default GREEN
  array Str = [N] string size N * 2
  struct Deep { c: Color, s: Str, n: [N] Deep2 format "{}" @< m post
  }
  struct Deep2 { v: F64 }
  type Al = Deep
  type Al2 = Al
  type Opaque = U64
  active component DP {
    async input port schedIn: Svc.Sched
    telemetry port tlmOut
    time get port timeGetOut
    event port eventOut
    text event port textEventOut
    command recv port cmdIn
    command reg port cmdRegOut
    command resp port cmdResponseOut
    product get port productGetOut
    product request port productRequestOut
    async product recv port productRecvIn priority 5
    product send port productSendOut
    @ rec ann
    product record R1: Al2 id 0x10
    product record R2: U8 array
    product record R3: Deep2 array id 0x30
    product record R4: string
    product record R5: Str id 0
    @ cont ann
    product container Cn1 id 0x100 default priority 10
    product container Cn2
    product container Cn3 default priority 0
    telemetry Tq: Opaque
    async command X(c: Color, s: string size N) opcode N
    event Ev(o: Opaque, al: Al2) severity activity low id N+1 format "{} {}"
  }
  instance dp: DP base id 0x1000 queue size 10 stack size 100 priority 3
  instance dp2: DP base id 0x2000 queue size 10 stack size 100 priority 3
  deployment topology T { instance dp
    instance dp2 }
}
