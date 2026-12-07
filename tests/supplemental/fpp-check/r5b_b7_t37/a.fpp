module template T(constant a: { x: U32 }) { constant c = a.x
 constant e = a.y }
module M { expand T(constant { x = 1 }) }
