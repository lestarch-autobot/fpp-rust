enum class { int, char, namespace }
array $array = [2] U8
struct $struct { $type: U8, $constant: $array, new: U8, delete: U8, this: U8 }
port $port($ref: U8, ref $in: U8, $template: U8) -> U8
module $module { constant $constant = 1
 constant auto = 2 }
constant NULL = 1
constant true_ = 1
type $type = U8
