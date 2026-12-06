module M {
  @ Annotation with unicode: é ü 日本語 😀
  enum E : U8 { A = 1, B = 2 } default B
  struct S { x: U32, y: [3] F64, z: string size 10, e: E } default { x = 1 }
  array A = [3] S
  type T
  constant c = 0x10 + 1000 * 2
  constant s = "tab\there \"q\" é"
  port P(a: U32, ref b: S, c: string size 5) -> E
  passive component C {
    sync input port pIn: P
    output port pOut: [2] P
    command recv port cmdIn
    command reg port cmdRegOut
    command resp port cmdResponseOut
    event port eventOut
    text event port textEventOut
    time get port timeGetOut
    telemetry port tlmOut
    param get port prmGetOut
    param set port prmSetOut
    sync command CMD(a: U32, s: string size 20) opcode 0x10
    event Ev(a: U32, e: E) severity warning high id 3 format "a {} e {}" throttle 5
    telemetry Ch: F32 id 1 update on change format "{.3f}" low { red -1, orange 0 } high { yellow 10 }
    param Prm: S default { x = 2, y = [1,2,3], z = "q", e = E.A } id 0x20 set opcode 0x80 save opcode 0x81
    match pOut with pIn
  }
  instance c1: C base id 0x100
  instance c2: C base id 0x200
  topology Top {
    instance c1
    instance c2
    connections X { c1.pOut[0] -> c2.pIn
                    c2.pOut -> c1.pIn }
    command connections instance c1
  }
}
