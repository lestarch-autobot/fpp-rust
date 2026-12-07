enum E { A }
passive component C {

  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut

  sync command a
  guarded command b(x: U8) opcode 0x10 priority 3
  sync command c(@ pre
 x: string size 3 @< post
 rf: E)
 @ ann
 sync command $command(a: U8)

}
instance c: C base id 0x100
deployment topology T {
  instance c

}
