port P(a: U32, ref b: string size 8, c: string) -> U32
port Q
module $module { module $component {
  constant $constant = 3
  passive component $passive {
    sync input port $sync: [$constant] P
    guarded input port $guarded: [1] P
    output port $output: [$constant] P
    output port $port: Q
    sync input port $input: Q
    match $output with $sync
    enum $enum { $type, $struct }
    struct $struct { $array: [2] $enum, $string: string size $constant }
    array $array = [$constant] $struct default [ { $array = $enum.$type, $string = "x" }, { $array = $enum.$type, $string = "" }, { $array = $enum.$struct, $string = "xyz" } ]
    constant $event = $constant + 1
    type $type = $array
    sync input port class: Q
    sync input port this: Q
    sync input port m_first: Q
  }
} }
