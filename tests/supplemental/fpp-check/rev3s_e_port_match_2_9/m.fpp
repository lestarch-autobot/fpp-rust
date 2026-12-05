passive component Q {
  sync input port inCc: [36] Ports.P
  match outBravo with inz
  sync input port inBB: [36] Ports.P
  output port outBBBB: [36] Ports.P
  output port outkilo: [36] Ports.P
  match outn with inq
  output port outrr: [36] Ports.P
  match outkilo with inBBBB
  output port outXx: [36] Ports.P
  sync input port inBBBB: [36] Ports.P
  match outXx with inCc
  sync input port inz: [36] Ports.P
  output port outBBAa: [36] Ports.P
  match outrr with inkilo
  sync input port inq: [36] Ports.P
  output port outBravo: [36] Ports.P
  sync input port inXx: [36] Ports.P
  match outc with inBB
  output port outc: [36] Ports.P
  match outBBAa with inrr
  sync input port inkilo: [36] Ports.P
  match outBBBB with inXx
  sync input port inoO: [36] Ports.P
  match outmm with inoO
  output port outn: [36] Ports.P
  sync input port inrr: [36] Ports.P
  output port outmm: [36] Ports.P
}
instance iz: Q base id 1000
instance iBBBB: Q base id 2000
instance iDq: Q base id 3000
instance ipp: Q base id 4000
instance iBBAa: Q base id 5000
instance iiI: Q base id 6000
instance iEEe: Q base id 7000
instance iCc: Q base id 8000
instance iq: Q base id 9000
topology T {
  instance iz
  instance iBBBB
  instance iDq
  instance ipp
  instance iBBAa
  instance iiI
  instance iEEe
  instance iCc
  instance iq
  connections GSs {
    iiI.outmm[0] -> iz.inoO
    iCc.outBBAa[0] -> iiI.inrr
    iBBBB.outn[0] -> iq.inq
    iCc.outBravo[1] -> iz.inz
    iCc.outBBBB[1] -> iDq.inXx
    iCc.outXx[1] -> iBBBB.inCc
    iBBBB.outmm[1] -> iDq.inoO
    iDq.outrr[1] -> iBBAa.inkilo
    iDq.outc[0] -> iEEe.inBB
    iBBBB.outrr[0] -> iiI.inkilo
    ipp.outc[1] -> iCc.inBB
    iDq.outBravo[0] -> iBBAa.inz
    iz.outBBAa[1] -> iq.inrr
    iBBBB.outmm[1] -> ipp.inoO
    iz.outBBBB[1] -> iCc.inXx
    iq.outn[1] -> ipp.inq
    iiI.outn[1] -> iBBAa.inq
    iz.outXx[1] -> iCc.inCc
    iiI.outc[1] -> iEEe.inBB
    iBBAa.outc[0] -> iBBAa.inBB
    iz.outrr[1] -> ipp.inkilo
    iBBAa.outBBAa[0] -> iEEe.inrr
    iCc.outc[0] -> ipp.inBB
    iBBAa.outBBBB[1] -> iBBBB.inXx
    iz.outc[0] -> iiI.inBB
    iq.outBBAa[1] -> iz.inrr
    iBBBB.outc[0] -> iDq.inBB
    iiI.outrr[1] -> iBBBB.inkilo
    iBBAa.outmm[1] -> iCc.inoO
    iDq.outBBAa[0] -> iq.inrr
    iBBBB.outBBAa[1] -> iiI.inrr
    iz.outBBAa[0] -> iq.inrr
    iq.outBBBB[1] -> iq.inXx
    iBBBB.outBravo[1] -> ipp.inz
    iBBAa.outBravo[1] -> iDq.inz
    iz.outmm[0] -> iCc.inoO
    ipp.outkilo[1] -> ipp.inBBBB
    iEEe.outBBAa[1] -> iBBAa.inrr
    iBBAa.outBravo[1] -> iq.inz
    iz.outXx[0] -> iCc.inCc
    ipp.outc[1] -> ipp.inBB
  }
  connections Gww {
    ipp.outn[1] -> iz.inq
    iiI.outBBAa[1] -> iCc.inrr
    iDq.outXx[0] -> ipp.inCc
    iCc.outrr[0] -> iz.inkilo
    iq.outBBBB[0] -> iq.inXx
    iDq.outXx[1] -> iEEe.inCc
    iCc.outXx[1] -> iq.inCc
    iBBAa.outXx[0] -> ipp.inCc
    iz.outmm[1] -> iiI.inoO
    iz.outrr[1] -> iEEe.inkilo
    iDq.outc[1] -> iiI.inBB
    iq.outn[0] -> iDq.inq
    ipp.outc[0] -> ipp.inBB
    iEEe.outBBAa[0] -> iDq.inrr
    iq.outmm[0] -> iEEe.inoO
    iBBAa.outn[0] -> iiI.inq
    iCc.outmm[1] -> iz.inoO
    iz.outXx[1] -> ipp.inCc
    iiI.outn[1] -> iDq.inq
    iEEe.outc[0] -> iiI.inBB
    iBBAa.outkilo[1] -> iq.inBBBB
    ipp.outmm[0] -> iBBBB.inoO
    iz.outkilo[1] -> iBBAa.inBBBB
    iiI.outBBBB[0] -> iBBBB.inXx
    iz.outkilo[0] -> iCc.inBBBB
    iiI.outc[0] -> iDq.inBB
    iDq.outn[0] -> iiI.inq
    iz.outrr[0] -> iq.inkilo
    ipp.outrr[0] -> iz.inkilo
    iiI.outrr[0] -> iiI.inkilo
    ipp.outXx[1] -> iBBAa.inCc
    iq.outBBAa[0] -> iz.inrr
    iz.outBBBB[1] -> ipp.inXx
    iEEe.outBBBB[0] -> iDq.inXx
    iq.outmm[1] -> iBBBB.inoO
    iq.outn[1] -> iBBBB.inq
    ipp.outkilo[0] -> ipp.inBBBB
    iDq.outBravo[1] -> iCc.inz
    iCc.outXx[0] -> iz.inCc
    iBBBB.outBBBB[0] -> iBBAa.inXx
    iq.outkilo[1] -> iEEe.inBBBB
  }
  connections GBBBB {
    iBBAa.outrr[0] -> iDq.inkilo
    iDq.outc[1] -> iBBBB.inBB
    iq.outBBAa[1] -> iDq.inrr
    iEEe.outBravo[0] -> iBBAa.inz
    iBBAa.outkilo[0] -> iz.inBBBB
    iDq.outmm[0] -> iBBBB.inoO
    iz.outc[1] -> iq.inBB
    iCc.outBBBB[0] -> iz.inXx
    ipp.outXx[0] -> iz.inCc
    iiI.outn[1] -> iCc.inq
    iiI.outBravo[0] -> ipp.inz
    iiI.outrr[1] -> iiI.inkilo
    iiI.outn[0] -> iz.inq
    iBBAa.outBravo[0] -> ipp.inz
    iq.outrr[1] -> iz.inkilo
    iDq.outBBBB[0] -> iCc.inXx
    iDq.outBBBB[1] -> iEEe.inXx
    iz.outXx[1] -> iiI.inCc
    iq.outkilo[0] -> iBBAa.inBBBB
    iDq.outBBAa[1] -> iEEe.inrr
    iEEe.outkilo[0] -> iq.inBBBB
    iEEe.outc[1] -> iDq.inBB
    iCc.outrr[1] -> iq.inkilo
    iEEe.outmm[0] -> iz.inoO
    iCc.outkilo[1] -> iz.inBBBB
    iBBAa.outBBAa[1] -> ipp.inrr
    iiI.outkilo[1] -> iDq.inBBBB
    iiI.outXx[0] -> iz.inCc
    iq.outc[0] -> iz.inBB
    iDq.outn[1] -> iq.inq
    iBBAa.outBBAa[1] -> iBBBB.inrr
    iiI.outBBBB[1] -> iz.inXx
    iCc.outkilo[0] -> iBBBB.inBBBB
    iBBBB.outXx[0] -> iCc.inCc
    iz.outBBBB[0] -> iiI.inXx
    iz.outBravo[0] -> iCc.inz
    iz.outmm[1] -> iBBAa.inoO
    iEEe.outn[0] -> iEEe.inq
    iBBBB.outmm[0] -> iq.inoO
    iBBAa.outBBBB[0] -> iz.inXx
  }
  connections Gj0 {
    iCc.outXx[1] -> iz.inCc
    ipp.outBBBB[0] -> iz.inXx
    iq.outXx[0] -> iCc.inCc
    iz.outn[0] -> ipp.inq
    iBBBB.outBBBB[1] -> iiI.inXx
    iBBBB.outBravo[0] -> iBBAa.inz
    iBBBB.outkilo[1] -> iCc.inBBBB
    iBBBB.outkilo[1] -> iiI.inBBBB
    iq.outBravo[0] -> iBBAa.inz
    iBBAa.outmm[0] -> iz.inoO
    iq.outkilo[1] -> iBBBB.inBBBB
    iBBBB.outBBAa[0] -> iBBAa.inrr
    ipp.outn[0] -> iq.inq
    iz.outBBBB[1] -> iBBAa.inXx
    iEEe.outrr[0] -> iz.inkilo
    iq.outrr[1] -> iDq.inkilo
    ipp.outBravo[1] -> iBBAa.inz
    ipp.outBravo[1] -> iiI.inz
    iz.outmm[1] -> iEEe.inoO
    iz.outrr[1] -> iCc.inkilo
    iDq.outkilo[0] -> iiI.inBBBB
    ipp.outBravo[0] -> iBBBB.inz
    iiI.outc[1] -> iz.inBB
    iEEe.outmm[1] -> iq.inoO
    iBBBB.outkilo[0] -> iq.inBBBB
    iCc.outmm[0] -> iBBAa.inoO
    iCc.outn[0] -> iiI.inq
    iq.outrr[0] -> iCc.inkilo
    iEEe.outn[1] -> iEEe.inq
    iiI.outkilo[0] -> iBBBB.inBBBB
    iBBAa.outc[1] -> iBBAa.inBB
    iBBAa.outBravo[1] -> iEEe.inz
    iCc.outBravo[0] -> iDq.inz
    ipp.outXx[1] -> iDq.inCc
    ipp.outBBAa[0] -> iBBAa.inrr
    iz.outn[1] -> iiI.inq
    iDq.outrr[0] -> iq.inkilo
    iiI.outBBAa[0] -> iBBBB.inrr
    iEEe.outXx[0] -> iDq.inCc
    iBBAa.outBravo[1] -> iBBBB.inz
  }
}
