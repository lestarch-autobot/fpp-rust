module MyLib {
  @ Snowman ☃ and rocket 🚀 and "quotes" \ backslash
  enum Mode : U8 { OFF = 0 @< off é
                   ON = 0x10 @< on 🚀
  } default ON
  array Vec = [3] F32 default [1.0, 2.0e0, -3] format "{.2f} ☃"
  struct S { a: [2] Vec, b: string size 4, m: Mode, $type: U8 } default { b = "é🚀" }
  port P(s: S, ref v: Vec, str: string size 0x20)
  @ A component
  active component C {
    include "ports.fppi"
    async command DO(a: S, b: string size 10) opcode 0x10 priority 3 drop
    sync command SET(m: Mode)
    event EV(m: Mode, s: string size 5) severity warning high id 0x20 format "m={} s={} 100%% 🚀" throttle 3
    telemetry T: Vec id 5 update on change format "{}" low { red -1.5, orange 0 } high { yellow 9 }
    param PR: U32 default 0xFFFFFFFF id 1 set opcode 0x80 save opcode 0x81
    async input port pin: [2] P priority 5 assert
    output port pout: [2] P
    guarded input port g: P
    match pout with pin
  }
}
