module template T(constant a: U32) { passive component K { sync command X opcode a
 event Ev severity warning low id a format "{}" throttle a } 
 instance k: K base id a }
module M { expand T(constant 4294967295) }
module N { expand T(constant 4294967296) }
