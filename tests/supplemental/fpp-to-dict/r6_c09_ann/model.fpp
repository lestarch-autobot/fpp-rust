
@ pre "quoted" \ back	tab é☃😀  
@ 
@   indented
@
dictionary constant K = 1 @< post1   
@< post2 \n
@<
@ only
@
dictionary constant L = 2
@< orphan
active component C {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut
  product get port productGetOut
  product request port productRequestOut
  async product recv port productRecvIn
  product send port productSendOut

  @ cmd ann
  async command K(
    @ arg pre
    a: U32 @< arg post
    @ b pre
    ref b: string size 10
  ) opcode 0x10 priority 3 drop @< cmd post
  @ ev
  event E(a: U32 @< a post
  ) severity warning high id 3 format "{} \"q\" {{}} é" throttle 5 every {seconds=1,useconds=999999} @< ev post
  @ tlm
  telemetry X: U32 @< post
  @ prm
  param P: string default "é\"" @< post

}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
