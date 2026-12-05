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
  telemetry Tgg: U32 id 60
  telemetry Tn: U32 id 151
  telemetry Trr: U32 id 139
  telemetry TSs: U32 id 33
  telemetry THk: U32 id 94
  telemetry Tc: U32 id 154
  telemetry Tpp: U32 id 121
  telemetry TBB: U32 id 160
  telemetry Tuu: U32 id 148
  telemetry TBBBB: U32 id 16
  telemetry TAaBB: U32 id 155
  telemetry TLL: U32 id 3
  telemetry Tz: U32 id 120
  telemetry TEEe: U32 id 66
  telemetry TEcho9: U32 id 141
  telemetry Talpha: U32 id 59
  telemetry Tj0: U32 id 49
  telemetry Tww: U32 id 177
  telemetry TCc: U32 id 138
  telemetry Tdd: U32 id 140
  telemetry TBravo: U32 id 183
  telemetry Tt1: U32 id 101
  telemetry ToO: U32 id 163
  telemetry Tmm: U32 id 38
  telemetry TAaAa: U32 id 174
  telemetry Tff: U32 id 162
  telemetry TDq: U32 id 166
  telemetry Tf_x: U32 id 133
  telemetry Tv: U32 id 99
  telemetry TBBAa: U32 id 178
  telemetry TAa: U32 id 180
  telemetry Tyy: U32 id 40
  telemetry TXx: U32 id 188
  telemetry Tkilo: U32 id 10
}
instance iEcho9: C base id 1000 queue size 10 stack size 100 priority 1
instance igg: C base id 2000 queue size 10 stack size 100 priority 1
instance iEEe: C base id 3000 queue size 10 stack size 100 priority 1
topology T {
  instance iEcho9
  instance igg
  instance iEEe
  telemetry packets P {
    packet Pww id 0 group 0 { igg.Tyy, igg.Tuu, igg.Trr }
    packet PiI id 61 group 1 { iEEe.Tc, iEcho9.Tuu, igg.TAaBB }
    packet PAa id 79 group 2 { igg.TBB, iEcho9.TBB, iEcho9.TLL }
    packet PSs id 65 group 0 { iEEe.Tz, igg.Tj0, iEcho9.TBravo }
    packet Prr id 55 group 1 { iEcho9.Tf_x, iEEe.TBB, igg.TBravo }
    packet PoO id 71 group 2 { iEcho9.TXx, iEEe.Tkilo, iEEe.TBBAa }
    packet PLL id 91 group 0 { iEEe.Tyy, igg.Tff, iEEe.Tf_x }
    packet Puu id 28 group 1 { iEcho9.TDq, iEcho9.TCc, iEEe.TCc }
    packet Pn id 4 group 2 { iEcho9.Talpha, iEcho9.Tgg, igg.TDq }
    packet Pj0 id 95 group 0 { iEcho9.Tv, iEcho9.TAaAa, iEcho9.Tj0 }
    packet PBB id 58 group 1 { igg.Tkilo, igg.Tww, iEcho9.Tmm }
    packet PCc id 96 group 2 { iEEe.TBBBB, iEcho9.Tz, iEEe.Tj0 }
    packet Pz id 84 group 0 { iEcho9.TEcho9, iEEe.TXx, igg.ToO }
    packet PBravo id 66 group 1 { iEcho9.Tpp, iEcho9.TBBBB, igg.Tv }
    packet PXx id 36 group 2 { iEEe.THk, iEEe.ToO, iEEe.TAa }
    packet PEcho9 id 69 group 0 { iEEe.Tff, igg.Tn, iEEe.Tgg }
    packet Pgg id 43 group 1 { iEcho9.TAaBB, igg.Tc, iEcho9.Tyy }
  } omit { iEEe.TBravo, iEcho9.Tdd, igg.TBBBB, iEEe.TDq, iEcho9.Tkilo, iEcho9.Tff, iEcho9.THk, igg.Tz, igg.TSs, iEcho9.Tc, igg.TXx, igg.TAaAa, iEEe.TAaBB, igg.TEcho9, iEcho9.Tww, igg.TCc, igg.Tpp }
}
