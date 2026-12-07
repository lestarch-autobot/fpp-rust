module template T(constant a: U32) { enum E { X = a, Y } 
 constant c = E.Y }
module M { expand T(constant 0xFFFFFFFF) }
