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
    packet PoO id 95 group 0 { igg.Tyy, igg.Tuu, igg.Trr, iEcho9.nope0 }
    packet PEcho9 id 15 group 1 { iEEe.Tc, iEcho9.Tuu, igg.TAaBB, iEcho9.nope1 }
    packet PSs id 21 group 2 { igg.TBB, iEcho9.TBB, iEcho9.TLL, iEcho9.nope2 }
    packet PHk id 64 group 0 { iEEe.Tz, igg.Tj0, iEcho9.TBravo, iEcho9.nope3 }
    packet Ppp id 38 group 1 { iEcho9.Tf_x, iEEe.TBB, igg.TBravo, iEcho9.nope4 }
    packet PBravo id 30 group 2 { iEcho9.TXx, iEEe.Tkilo, iEEe.TBBAa, iEcho9.nope5 }
    packet PAaBB id 84 group 0 { iEEe.Tyy, igg.Tff, iEEe.Tf_x, iEcho9.nope6 }
    packet PAaAa id 2 group 1 { iEcho9.TDq, iEcho9.TCc, iEEe.TCc, iEcho9.nope7 }
    packet Pz id 67 group 2 { iEcho9.Talpha, iEcho9.Tgg, igg.TDq, iEcho9.nope8 }
    packet Pww id 68 group 0 { iEcho9.Tv, iEcho9.TAaAa, iEcho9.Tj0, iEcho9.nope9 }
    packet Pq id 52 group 1 { igg.Tkilo, igg.Tww, iEcho9.Tmm, iEcho9.nope10 }
    packet Pgg id 6 group 2 { iEEe.TBBBB, iEcho9.Tz, iEEe.Tj0, iEcho9.nope11 }
    packet Pn id 78 group 0 { iEcho9.TEcho9, iEEe.TXx, igg.ToO, iEcho9.nope12 }
    packet PDq id 14 group 1 { iEcho9.Tpp, iEcho9.TBBBB, igg.Tv, iEcho9.nope13 }
    packet PBBBB id 43 group 2 { iEEe.THk, iEEe.ToO, iEEe.TAa, iEcho9.nope14 }
    packet Palpha id 16 group 0 { iEEe.Tff, igg.Tn, iEEe.Tgg, iEcho9.nope15 }
    packet PBBAa id 32 group 1 { iEcho9.TAaBB, igg.Tc, iEcho9.Tyy, iEcho9.nope16 }
  } omit { iEcho9.TAa, iEcho9.Tww, iEEe.Tmm, iEcho9.Tc, igg.Tpp, igg.TXx, iEcho9.TEEe, iEEe.TAaBB, iEEe.TEEe, iEcho9.ToO, iEEe.Tuu, igg.TAaAa, iEEe.TBravo, igg.TEEe, iEEe.Trr, igg.Tmm, iEEe.Tpp, igg.TBBAa, igg.THk, iEEe.TAaAa, iEcho9.Tff, iEEe.TSs, igg.TCc, igg.Tz, igg.TEcho9, iEcho9.Tdd, iEEe.TEcho9, igg.TAa, igg.Tt1, igg.Tdd, igg.Tf_x, igg.Tgg, iEcho9.Tt1, iEEe.Talpha, iEEe.Tn, iEEe.Tv, iEcho9.Tkilo, iEcho9.TSs, iEcho9.THk, iEEe.Tww, iEEe.Tt1, igg.Talpha, igg.TLL, iEcho9.TBBAa, iEcho9.Trr, iEcho9.Tn, iEEe.TLL, iEEe.TDq, iEEe.Tdd, igg.TBBBB, igg.TSs }
}
