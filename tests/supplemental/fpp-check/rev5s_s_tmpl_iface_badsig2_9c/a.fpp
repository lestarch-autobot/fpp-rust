module Fw { port Cmd
 port CmdReg
 port CmdResponse
 port PrmGet
 port PrmSet
 port Log
 port LogText
 port Time
 port Tlm
 port DpGet
 port DpSet
 port DpRequest
 port DpResponse
 port DpSend
 type Success }
port P
port Q(x: U32)
interface I {
 sync input port ptau1: P
 sync input port pBBBB: P
 sync input port pxi61: P
 sync input port peta59: P
 sync input port ppi35: P
 sync input port pBBAa: P
 sync input port ptau4: P
 sync input port pAaAa: P
 sync input port pAaBB: P
}
passive component C {
 sync input port ptau1: Q
 sync input port pBBBB: P
 sync input port pxi61: P
 sync input port peta59: P
 sync input port ppi35: Q
 sync input port pBBAa: P
 sync input port ptau4: P
 sync input port pAaAa: P
 sync input port pAaBB: P
}
instance c: C base id 0x100
module template T(instance i: I) { topology Top { instance i } }
module M { expand T(instance c) }
