@ pre E
@ pre E line 2
enum $enum: I8 {
  @ pre A
  $constant = -128 @< post A
  @ pre B

  $type = 127 @< post B
} default $type @< post E
@< post E 2
dictionary constant cb = true
dictionary constant ce = $enum.$type
dictionary constant cz = -0.0
dictionary constant cn = -0
dictionary constant cbig = -0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
dictionary constant cs = "\\\"\q\n" + "é"
dictionary constant cdiv = 7 / 2
dictionary constant cfdiv = 7 / 2.0
dictionary constant cmix = 16777217 + 0.0
dictionary constant csub = 0.1 + 0.2
type AA = $enum
type AB = AA
type AC = AB
@ S pre
struct $struct {
  @ m pre
  $array: [3] AC format "{}" @< m post
  s: string size 1 format "x{}y"
  f: F32 format "{.3e} %"
  g: F64 format "{g}{{}}"
  h: U64 format "{x}"
  i: I64 format "{o}"
  j: U8 format "{c}"
  b: bool
} default { h = 0xFFFFFFFFFFFFFFFF, i = -9223372036854775808, f = 3.4028235e38, g = 1e-310 }
array $port = [2] $struct default [ { j = 1 }, { j = 2, b = true } ] format "<{}>"
array Arr2 = [2] AC
module $module {
@ comp pre
active component $component {
  include "comp_ports.inc"
  @ cmd pre
  async command $command(
    @ arg pre
    $event: $struct @< arg post
    a: $port, b: Arr2, c: AC, d: string, e: bool, f: F64
  ) opcode 0x10 priority 0x7FFFFFFFFFFFFFFFFFFF drop @< cmd post
  async command K2 priority -5 block
  async command K3 hook
  async command K4 assert
  guarded command K5
  sync command K6(a: I64)
  event $telemetry(a: $struct, b: AC, c: string size 3, d: F32) severity warning high id 0x00 format "{} {} {} {.2f}" throttle 65535
  event E2 severity activity low format "100%% {{ }}"
  event E3(a: U8, b: U16, c: U32, d: U64, e: I8, f: I16, g: I32, h: I64) severity diagnostic format "{x}{o}{d}{c}{}{}{}{}" throttle 1
  telemetry $param: $struct id 5 update always format "{}"
  telemetry t5: U8 low { red -1, orange 0, yellow 1 } high { yellow 2, orange 3, red 4 }
  telemetry t2: F32 format "{.1g}" low { red -1e40 } high { red 0xFFFFFFFFFFFFFFFFFFFF }
  telemetry t3: I8 low { red -128 } high { red 127.5 }
  telemetry t4: AC
  external param $instance: $port default [ { }, { b = true } ] id 0xFFFFFFFE
  param p2: AC
  param p3: string size 2 default ""
  param p4: F32 default 0.1 set opcode 0x20
  param p5: F64 default -1e-400
  param p6: bool default true save opcode 0x30
  param p7: I64 default 0x7FFFFFFFFFFFFFFF
  product record $record: $struct array id 0
  product record r2: string size 9
  product container $container default priority 4294967296
  product container k2 id 0x7FFFFFFF default priority 0
}
}
instance $instance: $module.$component base id 0 queue size 10 stack size 1024 priority 1
module MM { deployment topology $topology { instance $instance
 telemetry packets $packet { packet $omit id 0 group 0 { $instance.$param, $instance.t2 }
   packet P1 group 255 { $instance.t3, $instance.t3, $instance.t4 } } omit { $instance.t5 }
 } }
