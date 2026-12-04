@ Escaped FPP keywords and C++ reserved words as names
module $module {
  module class {
    port $port2(a: U8)
    port $port(ref $type: U32, $string: string size 1, namespace: F32) -> bool
    @ component named with an FPP keyword
    queued component $component {
      sync input port $input: $port
      async input port $async: [2] $port2 priority 0x10 drop
      guarded input port $guarded: $port
      output port $output: [2] $port2
      match $output with $async
      command recv port cmdIn
      command reg port cmdRegOut
      command resp port cmdResponseOut
      event port eventOut
      text event port textEventOut
      time get port timeGetOut
      telemetry port tlmOut
      param get port prmGetOut
      param set port prmSetOut
      async command $command($opcode: U32, $ref: string size 0x4) opcode 0xFFFFFFFF priority 0 block
      guarded command $event
      event $event($severity: U32) severity warning low id 0xFFFFFFFF format "100%% {x} {{}} \"q\" \\ é😀" throttle 0xFFFF
      telemetry $telemetry: string size 1 id 0xFFFFFFFF update on change format "{}%"
      param $param: U8 default 0xFF id 0xFFFFFFFF set opcode 0 save opcode 1
      internal port $internal($internal: U8) priority 1 hook
    }
  }
}
