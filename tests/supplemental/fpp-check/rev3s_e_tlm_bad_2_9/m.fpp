active component C {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  param get port prmGetOut
  param set port prmSetOut
  telemetry port tlmOut
  text event port textEventOut
  time get port timeGetOut
  product get port productGetOut
  product request port productRequestOut
  async product recv port productRecvIn
  product send port productSendOut
  telemetry Tkilo: U32 id 7
  telemetry TBB: U32 id 11
  telemetry Tz: U32 id 5
  telemetry TCc: U32 id 23
  telemetry TXx: U32 id 53
  telemetry Trr: U32 id 10
  telemetry TBBBB: U32 id 47
  telemetry ToO: U32 id 51
  telemetry Tq: U32 id 42
}
instance irr: C base id 1000 queue size 10 stack size 100 priority 1
instance ic: C base id 2000 queue size 10 stack size 100 priority 1
instance iBravo: C base id 3000 queue size 10 stack size 100 priority 1
topology T {
  instance irr
  instance ic
  instance iBravo
  telemetry packets P {
    packet PBBBB id 84 group 0 { ic.TBBBB, irr.TXx, iBravo.TXx, iBravo.ToO, irr.nope0 }
    packet Pww id 28 group 1 { irr.TBB, irr.TBBBB, iBravo.TBBBB, irr.nope1 }
    packet Pff id 41 group 2 { ic.Tkilo, irr.TCc, irr.Tq, irr.nope2 }
    packet PBBAa id 89 group 0 { iBravo.TCc, iBravo.Tq, iBravo.Trr, irr.nope3 }
  } omit { iBravo.Tkilo, irr.Tz, irr.ToO, ic.Tz, ic.TCc, ic.TBB, ic.TXx, iBravo.TBB, ic.ToO, ic.Trr, ic.Tq, irr.Tkilo, irr.Trr, iBravo.Tz }
}
