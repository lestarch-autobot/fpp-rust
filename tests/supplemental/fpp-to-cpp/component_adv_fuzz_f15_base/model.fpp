module T {
  constant SZ = 4
  enum E : U8 { A = 1, B = 7 } default B
  enum E2 { Q, W }
  array Arr = [3] U32
  array ArrStr = [2] string size SZ
  array Fx = [2] F32 format "{.2f}"
  struct S { x: U32, y: string size 12, z: [2] F64, e: E }
  struct SS { s: S, a: Arr }
  type Abs
  type AU = U16
  type AAU = AU
  type AStr = string size 7
  type AAbs = Abs
  type AArr = Arr
  type AE = E
  type AS = S
  port P0
  port P1(a: U32)
  port P2(a: U8, ref b: S, c: E, d: Arr, e: AU, f: bool, g: F32)
  port PStr(a: string, b: string size SZ, ref c: string size 2, d: AStr)
  port PAbs(a: Abs, ref b: AAbs)
  port PRef(ref a: U32, ref b: E, ref c: AStr)
  port R0 -> U32
  port R1(a: U32, b: string) -> I8
  port RE(e: E) -> E
  port RS -> S
  port RStr(s: string) -> string size 8
  port RAbs -> Abs
  port RA -> AAU
  port RBool -> bool
  port RAStr -> AStr
  state machine Ext
  state machine SM { signal s
 initial enter X
 state X { on s enter X } }
  state machine SM2 { action a: U32
 action b
 guard g
 signal s: U32
 signal t: string
 signal u
 initial do { b } enter X
 state X { on s do { a } enter C
 on t enter Y
 on u if g enter Y }
 choice C { if g do { b } enter X else enter Y }
 state Y { entry do { b }
 exit do { b }
 on u enter X } }
}

module M {

  @ Component 0
  passive component c0_lower {
    guarded input port in2: T.RS
    param PRM_0: T.E default T.E.B id 0x4000 set opcode 0x80000 save opcode 0x80800
    sync command CMD_1 opcode 0x11000
    time get port timeGetOut
    @ annotation for in0
    @ line 2
    sync input port in0: serial
    command recv port cmdIn
    param get port prmGetOut
    telemetry CH_1: T.AStr
    param set port prmSetOut
    event EV_1(a0: I16) severity activity high format "{} \"q\""
    event EV_2(a0: F64, a1: string size 5, a2: T.S, a3: I64) severity activity low format "{g} {} {} {} {{x}}" throttle 41 every {seconds = 40, useconds = 405685}
    telemetry port tlmOut
    telemetry CH_0: I8 update always
    command resp port cmdResponseOut
    event port eventOut
    param PRM_2: T.ArrStr
    output port out0: [2] T.RBool
    text event port textEventOut
    event EV_5 severity command id 0x2500 format " \"q\""
    param PRM_3: U8 set opcode 0x83000 save opcode 0x83800
    guarded input port in3: [1] serial
    param PRM_1: bool set opcode 0x81000 save opcode 0x81800
    external param PRM_5: F32
    guarded command CMD_0(p0: T.ArrStr, p1: T.AS)
    sync input port in1: T.P1
    event EV_3(a0: bool, a1: T.E, a2: T.E2) severity activity high format "{} {} {}"
    event EV_0(a0: T.AE) severity warning low format "{} {{x}}"
    command reg port cmdRegOut
    event EV_4(a0: string size 5, a1: U8, a2: T.Fx) severity command format "{} {c} {}" throttle T.SZ every {seconds = 2}
    param PRM_4: T.AArr set opcode 0x84000 save opcode 0x84800
  } @< post annotation

  @
  @ after empty
  queued component ABC1 {
    external param PRM_0: T.AU
    state machine instance sm0: Local priority T.SZ assert
    async input port in2: serial priority 4 drop
    command reg port cmdRegOut
    async input port in1: [1] Svc.Sched priority T.SZ block
    command recv port cmdIn
    param get port prmGetOut
    param PRM_1: I8 default -7 set opcode 0x81000 save opcode 0x81800
    param set port prmSetOut
    guarded input port in0: T.PRef
    command resp port cmdResponseOut
    telemetry CH_0: U64
    telemetry port tlmOut
    state machine Local { action a: T.E
 signal s: T.E
 guard g: T.E
 initial enter X
 state X { on s if g do { a } enter X } }
    time get port timeGetOut
  }

  @
  @ after empty
  queued component c2_lower {
    telemetry CH_1: T.AArr update always
    command resp port cmdResponseOut
    command recv port cmdIn
    telemetry CH_3: string size 5 update always format "{} \"q\""
    command reg port cmdRegOut
    telemetry CH_5: T.ArrStr update always format "{} \"q\""
    async input port in2: [T.SZ] T.PRef 
    param set port prmSetOut
    async command CMD_0(p0: F32, p1: I32, p2: F32) priority 3 hook
    event port eventOut
    param PRM_0: T.Arr
    telemetry CH_0: F64 update on change
    guarded command CMD_1(
      p0: F32 @< post
      
      p1: T.AArr
      p2: T.Arr
      @ pre 3
      p3: T.AS
    )
    async input port in0: [2] T.P2 priority T.SZ assert
    telemetry port tlmOut
    time get port timeGetOut
    telemetry CH_2: bool update always
    sync input port in1: serial
    output port out0: [T.SZ] serial
    telemetry CH_4: I64 update on change format "{} 100%%"
    param get port prmGetOut
    text event port textEventOut
  }

  active component C3 {
    output port out0: [2] T.P1
    @ annotation for in0
    @ line 2
    guarded input port in0: [T.SZ] serial
    external param PRM_0: string size T.SZ default "" id 0x4000
    event EV_1(a0: I32, a1: string size 5, a2: T.AStr, a3: F64) severity command format "{x} {} {} {f} tab\\t"
    output port out1: serial
    command reg port cmdRegOut
    command recv port cmdIn
    sync input port in2: T.RAStr
    async input port in1: [2] T.PAbs 
    command resp port cmdResponseOut
    text event port textEventOut
    param set port prmSetOut
    output port out3: [2] T.RBool
    event EV_2(a0: F32) severity diagnostic id 0x2200 format "{e} {{x}}"
    event port eventOut
    event EV_4 severity command format " 100%%" throttle 38
    event EV_5(a0: string size T.SZ, a1: U32) severity fatal format "{} {} tab\\t"
    event EV_0(a0: string size 5, a1: I64, a2: T.E2, a3: T.SS) severity activity low format "{} {d} {} {}"
    output port out2: T.PAbs
    param get port prmGetOut
    event EV_3(a0: T.S, a1: string size 5, a2: I64, a3: T.AArr) severity warning low format "{} {} {} {} 100%%"
    time get port timeGetOut
  }

  active component Comp_4_X {
    enum LE { L1, L2 }
    command reg port cmdRegOut
    command recv port cmdIn
    async command CMD_3(p0: bool, p1: string) 
    product send port productSendOut
    event port eventOut
    telemetry CH_LE: LE
    product record REC_2: I32
    guarded command CMD_4(p0: T.AU, p1: T.Arr)
    product record REC_1: T.E2 array id 0x2100
    async command CMD_1(p0: T.S) 
    time get port timeGetOut
    product record REC_0: T.Fx
    text event port textEventOut
    sync command CMD_0(p0: U16)
    async input port in0: serial hook
    async product recv port productRecvIn priority 6 
    event EV_0(a0: I32, a1: F64, a2: T.E, a3: F64) severity activity low id 0x2000 format "{d} {f} {} {.3f} é☃"
    output port out0: [T.SZ] T.RA
    command resp port cmdResponseOut
    sync command CMD_2 opcode 0x12000
    product get port productGetOut
    telemetry port tlmOut
    product container CNT_0
    product request port productRequestOut
  }

  @ Component 5
  passive component ABC5 {
    output port out2: [1] T.P1
    output port out1: [T.SZ] T.PRef
    event port eventOut
    event EV_1(a0: F32, a1: T.AStr) severity activity high id 0x2100 format "{g} {} %d %s" throttle T.SZ every {seconds = 2}
    sync input port in3: [T.SZ] T.RStr
    guarded input port in0: serial
    sync input port mIn: [3] T.P1
    guarded input port in1: T.RS
    output port out3: [2] T.P1
    text event port textEventOut
    match mOut with mIn
    time get port timeGetOut
    @ annotation for in2
    @ line 2
    guarded input port in2: serial
    output port mOut: [3] T.P1
    output port out0: Svc.Sched
    telemetry CH_1: T.E update on change
    telemetry port tlmOut
    telemetry CH_0: string update on change
    event EV_0(a0: T.AStr, a1: T.AS, a2: T.AE, a3: T.Arr) severity activity high format "{} {} {} {} 100%%" throttle 9
  } @< post annotation

  queued component c6_lower {
    async input port in2: [T.SZ] T.P1 assert
    sync input port in1: Svc.Sched
    product request port productRequestOut
    product container CNT_0 default priority 1
    param get port prmGetOut
    product record REC_1: T.AStr
    product get port productGetOut
    command reg port cmdRegOut
    output port out3: T.PRef
    output port out2: serial
    product container CNT_2 default priority 3
    async command CMD_2(p0: T.E2, p1: F64) 
    param set port prmSetOut
    async input port in3: T.PRef hook
    async product recv port productRecvIn priority T.SZ 
    product send port productSendOut
    param PRM_0: T.E
    @ annotation for in0
    @ line 2
    async input port in0: T.PStr priority 14 
    product container CNT_1
    command resp port cmdResponseOut
    guarded command CMD_4
    sync command CMD_1(p0: T.SS, p1: T.S, p2: T.E) opcode 0x11000
    sync command CMD_0(p0: I64, p1: U8, p2: U8, p3: T.E)
    command recv port cmdIn
    guarded input port in4: [2] serial
    time get port timeGetOut
    output port out0: [1] T.PRef
    product record REC_0: F32 array
    sync command CMD_3
    output port out1: serial
  }

  passive component ABC7 {
    text event port textEventOut
    output port out1: [T.SZ] Svc.Sched
    guarded input port in0: [T.SZ] T.P0
    output port out0: [2] T.P0
    time get port timeGetOut
    event EV_0(a0: T.AAU) severity diagnostic id 0x2000 format "{} é☃" throttle 9
    event port eventOut
  }

  queued component c8_lower {
    event port eventOut
    state machine instance sm1: Local 
    state machine Local { action a: T.E
 signal s: T.E
 guard g: T.E
 initial enter X
 state X { on s if g do { a } enter X } }
    telemetry port tlmOut
    output port out0: [T.SZ] T.RBool
    command resp port cmdResponseOut
    state machine instance sm2: T.Ext assert
    telemetry CH_0: T.AAU update on change
    time get port timeGetOut
    output port out1: T.RAStr
    command reg port cmdRegOut
    param set port prmSetOut
    @ annotation for in1
    @ line 2
    async input port in1: T.P0 priority T.SZ block
    state machine instance sm0: T.SM priority 9 hook
    event EV_0(a0: T.S) severity activity low format "{} %d %s" throttle T.SZ every {seconds = 2}
    text event port textEventOut
    param PRM_0: I16 default -1
    telemetry CH_1: I64 update on change
    output port out2: T.R0
    guarded input port in0: T.RAbs
    param PRM_1: bool default true
    command recv port cmdIn
    param get port prmGetOut
  } @< post annotation

  queued component ABC9 {
    async input port in3: T.P0 drop
    product record REC_1: U32
    param PRM_4: T.AE default T.E.A
    sync input port in2: T.PAbs
    command reg port cmdRegOut
    param set port prmSetOut
    telemetry port tlmOut
    output port out0: T.PAbs
    product request port productRequestOut
    param PRM_3: T.AS
    command resp port cmdResponseOut
    product container CNT_1 default priority 6
    product record REC_2: T.E2 id 0x2200
    param PRM_5: I16 default -1 set opcode 0x85000 save opcode 0x85800
    product container CNT_2
    product send port productSendOut
    sync product recv port productRecvIn
    product container CNT_0 id 0x1000
    state machine Local { action a: T.E
 signal s: T.E
 guard g: T.E
 initial enter X
 state X { on s if g do { a } enter X } }
    output port out1: T.P0
    async input port in1: serial priority 7 hook
    param PRM_2: U32 default 1+2 id 0x4200
    product record REC_0: bool
    telemetry CH_0: T.E2 update on change
    param PRM_1: T.SS id 0x4100
    external param PRM_0: F64 default -2.5e3
    time get port timeGetOut
    state machine instance sm0: T.SM2 assert
    sync input port in0: T.RAStr
    param get port prmGetOut
    @ annotation for in4
    @ line 2
    sync input port in4: T.RAbs
    command recv port cmdIn
  }

  @ multi
  @ line */ %s \n "q"
  active component ABC10 {
    event port eventOut
    param get port prmGetOut
    internal port ip0(p0: I16) drop
    sync command CMD_0(p0: string size 5, p1: T.AU, p2: T.ArrStr, p3: I8)
    command reg port cmdRegOut
    external param PRM_0: T.ArrStr
    event EV_0 severity warning high format " é☃"
    text event port textEventOut
    telemetry CH_0: I32 update always
    param set port prmSetOut
    telemetry port tlmOut
    time get port timeGetOut
    command resp port cmdResponseOut
    command recv port cmdIn
    telemetry CH_1: T.AArr update on change
    param PRM_1: T.S id 0x4100
  }

  @ multi
  @ line */ %s \n "q"
  active component Comp_11_X {
    internal port ip0(p0: F32) block
    telemetry port tlmOut
    output port out2: serial
    product record REC_0: I16 array id 0x2000
    guarded command CMD_1(p0: I64, p1: string, p2: T.E) opcode 0x11000
    output port out1: Svc.Sched
    product send port productSendOut
    product container CNT_1 default priority 3
    param get port prmGetOut
    product request port productRequestOut
    time get port timeGetOut
    product container CNT_0 default priority 6
    command reg port cmdRegOut
    param set port prmSetOut
    product container CNT_2 id 0x1200
    command recv port cmdIn
    product get port productGetOut
    @ annotation for in0
    @ line 2
    guarded input port in0: [1] T.PRef
    guarded command CMD_0(p0: T.AE, p1: T.AArr, p2: F64, p3: U8)
    async product recv port productRecvIn priority T.SZ 
    output port out3: [T.SZ] T.PRef
    async input port in1: [T.SZ] Svc.Sched priority 6 drop
    output port out0: [T.SZ] T.R1
    command resp port cmdResponseOut
  } @< post annotation

  @ Component 12
  active component ABC12 {
    param PRM_0: T.S default {x=1,y="yy",z=2.0,e=T.E.A}
    command recv port cmdIn
    param get port prmGetOut
    product request port productRequestOut
    @ annotation for in3
    @ line 2
    async input port in3: serial 
    param PRM_1: U8 default 7
    event EV_1(a0: T.AU) severity diagnostic format "{} {{x}}"
    text event port textEventOut
    guarded input port in4: [1] T.PRef
    param set port prmSetOut
    async input port in5: [2] T.P2 priority T.SZ drop
    event EV_0(a0: string size T.SZ) severity activity high format "{} é☃" throttle 26 every {seconds = 7, useconds = 7064}
    async product recv port productRecvIn priority 1 hook
    async input port in1: [2] T.P2 priority 19 
    time get port timeGetOut
    product get port productGetOut
    sync input port in2: T.RA
    command reg port cmdRegOut
    command resp port cmdResponseOut
    event port eventOut
    async input port in0: T.P0 drop
    product send port productSendOut
  }

  active component ABC13 {
    @ annotation for in3
    @ line 2
    sync input port in3: [1] serial
    command recv port cmdIn
    param set port prmSetOut
    param get port prmGetOut
    time get port timeGetOut
    event EV_3(a0: string size T.SZ) severity diagnostic format "{} \"q\""
    output port out2: [2] T.RAStr
    product get port productGetOut
    event EV_0(a0: string) severity fatal format "{} {{x}}" throttle 31
    internal port ip2(p0: T.AArr, p1: string size T.SZ, p2: T.AAbs) hook
    command resp port cmdResponseOut
    product container CNT_1
    product container CNT_0 id 0x1000 default priority 8
    text event port textEventOut
    product request port productRequestOut
    event port eventOut
    event EV_4(a0: I16, a1: T.Fx) severity activity low format "{} {} 100%%" throttle 24 every {seconds = 57, useconds = 588224}
    sync input port in1: [T.SZ] T.RA
    output port out1: [1] T.PStr
    event EV_5(a0: T.AU, a1: I32, a2: T.Fx) severity warning high id 0x2500 format "{} {x} {} {{x}}" throttle T.SZ every {seconds = 2}
    product record REC_0: F64
    async input port in0: serial priority 12 drop
    event EV_2(a0: T.AStr) severity command format "{} %d %s" throttle 35
    param PRM_0: T.AStr id 0x4000
    event EV_1(a0: I64, a1: T.E, a2: T.AU, a3: T.AAU) severity activity high format "{d} {} {} {} 100%%" throttle 12
    product send port productSendOut
    output port out0: [2] T.RBool
    internal port ip0(p0: bool, p1: T.AS, p2: U16, p3: T.E) priority T.SZ 
    guarded product recv port productRecvIn
    command reg port cmdRegOut
    @ annotation for in2
    @ line 2
    async input port in2: T.P0 priority T.SZ 
    @ annotation for in4
    @ line 2
    async input port in4: T.P1 priority 1 block
    internal port ip1(p0: I64) priority 8 assert
  } @< post annotation

  @
  @ after empty
  passive component ABC14 {
    guarded command CMD_4(p0: T.Arr, p1: F64) opcode 0x14000
    event EV_1(a0: T.AU, a1: I32, a2: T.Arr, a3: F32) severity warning low id 0x2100 format "{} {x} {} {.2f} 100%%"
    telemetry CH_0: bool format "{} %d %s"
    event EV_0(a0: T.AS, a1: I8, a2: U32) severity activity high id 0x2000 format "{} {d} {x} 100%%"
    time get port timeGetOut
    command recv port cmdIn
    guarded command CMD_3(p0: U8, p1: U8, p2: T.E)
    command resp port cmdResponseOut
    command reg port cmdRegOut
    guarded command CMD_1(p0: bool, p1: U16, p2: T.Fx, p3: U8)
    guarded command CMD_2
    @ annotation for in1
    @ line 2
    guarded input port in1: T.PStr
    guarded input port in2: [T.SZ] Svc.Sched
    text event port textEventOut
    guarded command CMD_0(p0: T.ArrStr, p1: T.Fx, p2: T.E)
    sync input port in3: [1] Svc.Sched
    event port eventOut
    telemetry port tlmOut
    guarded input port in0: [T.SZ] T.RS
  }

  @ Component 15
  active component c15_lower {
    time get port timeGetOut
    product record REC_1: T.S
    async input port forced: T.P0
    command reg port cmdRegOut
    product record REC_0: T.AU array id 0x2000
    output port out0: [2] T.RBool
    external param PRM_1: U64
    param set port prmSetOut
    external param PRM_3: T.Arr default [1,2,3]
    param PRM_0: T.Fx
    command recv port cmdIn
    product container CNT_0 id 0x1000
    product get port productGetOut
    product request port productRequestOut
    async product recv port productRecvIn 
    product send port productSendOut
    command resp port cmdResponseOut
    external param PRM_4: string size 5 default "abc"
    param get port prmGetOut
    external param PRM_5: I64 default -1 id 0x4500
    param PRM_2: string size 5
  }

  @
  @ after empty
  active component C16 {
    sync command CMD_4
    product request port productRequestOut
    product record REC_1: T.AArr
    @ annotation for in1
    @ line 2
    guarded input port in1: T.P1
    output port out0: T.PRef
    product record REC_2: T.ArrStr id 0x2200
    guarded input port in2: T.P1
    param PRM_1: T.AE
    telemetry CH_0: T.AStr
    product record REC_0: U64 id 0x2000
    command recv port cmdIn
    param set port prmSetOut
    @ annotation for in0
    @ line 2
    async input port in0: [2] T.PRef priority 5 block
    time get port timeGetOut
    command resp port cmdResponseOut
    param PRM_0: T.AAU
    command reg port cmdRegOut
    product record REC_3: U16
    product container CNT_0 default priority 9
    output port out1: [2] T.R1
    guarded command CMD_1(p0: T.S, p1: I8, p2: I32, p3: F32)
    param get port prmGetOut
    guarded command CMD_2(
      p0: string size 5
      p1: T.AStr
      @ pre 2
      p2: F64
    )
    async command CMD_3(p0: T.ArrStr, p1: I8, p2: T.E) opcode 0x13000 
    telemetry port tlmOut
    internal port ip0(p0: U32, p1: U64) drop
    async product recv port productRecvIn assert
    async command CMD_0(p0: T.AE, p1: F64, p2: T.Fx, p3: T.AU) priority 12 
    product get port productGetOut
    product send port productSendOut
  } @< post annotation

  @
  @ after empty
  active component Comp_17_X {
    text event port textEventOut
    event EV_0(a0: T.AE, a1: U8, a2: F32) severity command format "{} {d} {.5e} %d %s" throttle 4 every {seconds = 99, useconds = 406834}
    event port eventOut
    product request port productRequestOut
    product send port productSendOut
    async input port in1: T.PStr drop
    @ annotation for in2
    @ line 2
    sync input port in2: [2] serial
    time get port timeGetOut
    command reg port cmdRegOut
    product get port productGetOut
    command recv port cmdIn
    @ annotation for in3
    @ line 2
    async input port in3: [T.SZ] T.P2 priority T.SZ 
    command resp port cmdResponseOut
    guarded product recv port productRecvIn
    output port out0: [T.SZ] T.R1
    guarded input port in0: T.RA
    telemetry port tlmOut
    sync command CMD_1(p0: string size T.SZ, p1: string size 5) opcode 0x11000
    sync command CMD_0(
      p0: bool
    )
  } @< post annotation

  queued component Comp_18_X {
    time get port timeGetOut
    telemetry CH_5: I32 update always
    event port eventOut
    sync input port in1: T.PStr
    async input port in0: T.P0 drop
    async input port in3: T.PRef priority T.SZ block
    telemetry CH_2: T.ArrStr update always
    telemetry CH_3: string
    async command CMD_1(
      p0: T.S
    ) opcode 0x11000 priority T.SZ 
    command recv port cmdIn
    telemetry CH_4: T.AU update on change
    command reg port cmdRegOut
    async command CMD_0(p0: string size T.SZ, p1: T.SS) assert
    telemetry CH_1: string size 5 update always
    text event port textEventOut
    command resp port cmdResponseOut
    telemetry CH_0: U64 update on change
    @ annotation for in2
    @ line 2
    guarded input port in2: [1] T.RBool
    param set port prmSetOut
    telemetry port tlmOut
    param get port prmGetOut
    event EV_0(a0: T.Arr, a1: bool) severity diagnostic id 0x2000 format "{} {} tab\\t"
  } @< post annotation

  active component c19_lower {
    guarded command CMD_0(p0: T.S)
    event EV_0(a0: U32, a1: U8) severity activity low id 0x2000 format "{x} {d} tab\\t" throttle 23 every {seconds = 25, useconds = 760452}
    time get port timeGetOut
    command reg port cmdRegOut
    @ annotation for in1
    @ line 2
    sync input port in1: T.PAbs
    @ annotation for in3
    @ line 2
    async input port in3: [2] T.P0 
    telemetry CH_0: T.Fx update on change format "{} {{x}}"
    param set port prmSetOut
    telemetry port tlmOut
    param PRM_1: F64 set opcode 0x81000 save opcode 0x81800
    output port out0: T.PStr
    text event port textEventOut
    param PRM_0: T.ArrStr set opcode 0x80000 save opcode 0x80800
    command resp port cmdResponseOut
    command recv port cmdIn
    telemetry CH_1: F32 update always format "{e}"
    async command CMD_1(p0: I64, p1: T.AE) priority T.SZ block
    sync input port in2: [1] serial
    @ annotation for in0
    @ line 2
    guarded input port in0: serial
    event port eventOut
    param get port prmGetOut
  } @< post annotation

}
