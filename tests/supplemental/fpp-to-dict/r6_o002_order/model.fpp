module M {
enum E { aA, ZYk }
struct S { YxBxa: U8, cy0kYK_: U8 }
enum Z9_zaKaZ9 { A, B }
dictionary type Z0_b_bB = U16
dictionary constant Zy_b9k0Y_ = true
dictionary constant ZZZK9bk0YY = E.aA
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
  async command Q9z9
  async command QKkZy99Zx
  event Q9yBZKYK severity activity high format "x"
  event czk9zzkYK_ severity activity high format "x"
  telemetry Q_yxx0zYB: M.S
  telemetry qZyxAkKZY: M.S
  param aYAa: U8
  param axByA: U8
  product record QKz: M.E
  product record Xa0Y: M.E
  product container a
  product container ZbByaA

}
instance ba: C base id 65536 queue size 10 stack size 1024 priority 1
instance ZbKbY: C base id 131072 queue size 10 stack size 1024 priority 1
deployment topology T {
  instance ZbKbY
  instance ba
  telemetry packets ak0Kx {
    packet Q group 2 {  }
    packet _akBbaaZxy group 4 { ba.Q_yxx0zYB, ba.qZyxAkKZY }
  } omit { ZbKbY.Q_yxx0zYB, ZbKbY.qZyxAkKZY }
  telemetry packets cBAyyZKA {
    packet Q group 2 {  }
    packet _akBbaaZxy group 4 { ba.Q_yxx0zYB, ba.qZyxAkKZY }
  } omit { ZbKbY.Q_yxx0zYB, ZbKbY.qZyxAkKZY }
}
