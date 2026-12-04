constant $constant = 1
enum $enum { $module = 2, $type = 5 }
array $array = [$constant] $enum
struct $struct { $port: U8, $default: $array }
port $port($ref: U8, ref $string: string)
type $type = $struct
module $module { constant $true = false }
constant NULL = 1
constant __x = 2
constant _A = 3
