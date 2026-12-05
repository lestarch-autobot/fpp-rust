module Ete {
  active component Cmp {
    async input port pIn: [2] P priority 3 drop
    sync input port pSync: P
    guarded input port pG: P
    output port pOut: [N / 128] P
    command recv port cmdIn
    command reg port cmdRegOut
    command resp port cmdResponseOut
    event port logOut
    text event port logTextOut
    time get port timeGetOut
    telemetry port tlmOut
    param get port prmGetOut
    param set port prmSetOut
    async command Opcode(Opcode: U32, EventId: Couleur) opcode 0x10 priority 2 block
    sync command C2
    event Opcode(Opcode: U32, s: string size 5) severity activity high id 7 format "Opcode {x} {}" throttle 3
    event EventId(c: Couleur) severity warning low format "c={}"
    telemetry ChannelId: F32 id 0x20 update on change format "{.2f}" low { red -1.0, yellow 0 } high { red 3 }
    telemetry T2: Alias
    param ParamId: Pts default [{x=1,y=2,tag="a",c=Couleur.Rouge,a=[1,2,3]},{x=1,y=2,tag="a",c=Couleur.Rouge,a=0},{x=1,y=2,tag="a",c=Couleur.Rouge,a=0},{x=1,y=2,tag="a",c=Couleur.Rouge,a=0}] id 0x30 set opcode 0x80 save opcode 0x81
    internal port ip(a: U8) priority 1 assert
    state machine SM
    state machine instance sm: SM priority 4 hook
  }
  state machine SM {
    action a
    guard g
    signal s: Pt
    initial enter S1
    state S1 { on s if g do { a } enter S2 }
    state S2 { on s enter S1 }
  }
}
