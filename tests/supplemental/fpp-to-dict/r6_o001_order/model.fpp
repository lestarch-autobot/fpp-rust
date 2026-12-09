module M {
enum E { cKkkAzA9k9 }
struct S { qkBA9aK: U8 }
array _xkkaY9 = [3] E
dictionary constant Z = 1
}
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
  async command aa0yB0Ya_
  event X9_BZByB severity activity high format "x"
  telemetry qa0K_: M.S
  param byY: U8
  product record YY: M.E
  product container Z0_KyBzzx

}
instance q0xKa9BYk: C base id 65536 queue size 10 stack size 1024 priority 1
deployment topology T {
  instance q0xKa9BYk
  telemetry packets _9Ya9a {
    packet _ybZ_Yk group 4 { q0xKa9BYk.qa0K_, q0xKa9BYk.qa0K_ }
  } omit {  }
}
