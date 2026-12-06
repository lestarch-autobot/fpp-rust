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
 sync input port pBBBB: P
 sync input port ptau10: P
 sync input port pAaAa: P
 sync input port pAaBB: P
 sync input port pBBAa: P
}
passive component C {
 sync input port pBBBB: Q
 sync input port ptau10: P
 sync input port pAaAa: Q
 sync input port pAaBB: P
 sync input port pBBAa: P
}
instance c: C base id 0x100
module template T(instance i: I) { topology Top { instance i } }
module M { expand T(instance c) }
