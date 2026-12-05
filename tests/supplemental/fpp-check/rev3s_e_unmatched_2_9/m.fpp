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
  connections GDq {
    ipp.outkilo -> iz.inBBBB
    iq.outXx -> ipp.inCc
    ipp.outBBAa -> iBBBB.inrr
    iBBAa.outn -> iiI.inq
    iDq.outBravo -> iz.inz
    iBBBB.outrr -> iCc.inkilo
    iDq.outc -> ipp.inBB
    iz.outkilo -> iBBAa.inBBBB
    iDq.outkilo -> ipp.inBBBB
    iCc.outkilo -> iDq.inBBBB
    iz.outBravo -> iEEe.inz
    iDq.outrr -> iz.inkilo
    ipp.outc -> iq.inBB
    iCc.outXx -> iCc.inCc
    iBBBB.outBBAa -> ipp.inrr
    iEEe.outXx -> ipp.inCc
    iEEe.outc -> ipp.inBB
    iz.outBBBB -> ipp.inXx
    iBBBB.outBravo -> iCc.inz
    iCc.outrr -> iz.inkilo
    ipp.outn -> iBBAa.inq
    iBBBB.outc -> iBBAa.inBB
    iz.outmm -> iCc.inoO
    iz.outkilo -> iz.inBBBB
    iCc.outmm -> iBBBB.inoO
    iEEe.outBBBB -> iz.inXx
    iEEe.outBBBB -> iz.inXx
    iCc.outc -> iCc.inBB
    iEEe.outmm -> iBBAa.inoO
    ipp.outBBBB -> iBBBB.inXx
    iBBBB.outmm -> iBBAa.inoO
    iDq.outBBBB -> iiI.inXx
    iiI.outBBAa -> iq.inrr
    iq.outn -> iz.inq
    iz.outBBAa -> iz.inrr
    iBBBB.outrr -> iq.inkilo
    iq.outBBBB -> iEEe.inXx
    iDq.outmm -> iBBBB.inoO
    iz.outmm -> iDq.inoO
    iBBAa.outc -> iBBAa.inBB
    iCc.outXx -> iq.inCc
  }
  connections GBBBB {
    iCc.outBBBB -> ipp.inXx
    iDq.outmm -> iBBBB.inoO
    iBBBB.outn -> iq.inq
    iiI.outn -> iDq.inq
    iCc.outrr -> iDq.inkilo
    iBBAa.outmm -> iz.inoO
    iBBAa.outXx -> iBBAa.inCc
    iCc.outBravo -> iq.inz
    iDq.outBravo -> iDq.inz
    ipp.outXx -> iEEe.inCc
    iEEe.outBBBB -> iBBBB.inXx
    iDq.outn -> iDq.inq
    iDq.outkilo -> iz.inBBBB
    iBBAa.outBBBB -> iDq.inXx
    iBBAa.outc -> ipp.inBB
    iEEe.outmm -> iEEe.inoO
    iz.outn -> iq.inq
    iq.outBBAa -> iDq.inrr
    iiI.outBBBB -> iEEe.inXx
    iq.outmm -> iDq.inoO
    iBBAa.outmm -> ipp.inoO
    iCc.outBravo -> iDq.inz
    ipp.outBBBB -> iEEe.inXx
    iq.outXx -> iz.inCc
    ipp.outBravo -> iDq.inz
    iiI.outrr -> iEEe.inkilo
    ipp.outXx -> iq.inCc
    iCc.outkilo -> iBBAa.inBBBB
    iBBAa.outBBAa -> ipp.inrr
    iz.outBBAa -> iDq.inrr
    iCc.outrr -> iCc.inkilo
    iiI.outXx -> iBBAa.inCc
    iCc.outBBAa -> iBBBB.inrr
    ipp.outc -> iBBAa.inBB
    iz.outXx -> iCc.inCc
    iz.outn -> iz.inq
    iBBAa.outmm -> iq.inoO
    iq.outBBAa -> iz.inrr
    iCc.outn -> iiI.inq
    iq.outc -> iiI.inBB
    iz.outBravo -> iiI.inz
  }
  connections GLL {
    ipp.outBBAa -> ipp.inrr
    iDq.outn -> iz.inq
    iDq.outBBAa -> iDq.inrr
    iDq.outrr -> iDq.inkilo
    iz.outrr -> iiI.inkilo
    iCc.outc -> iEEe.inBB
    iq.outrr -> iCc.inkilo
    iEEe.outrr -> iCc.inkilo
    ipp.outc -> ipp.inBB
    iz.outn -> iq.inq
    ipp.outBBAa -> iDq.inrr
    iBBAa.outc -> iDq.inBB
    iiI.outBravo -> iDq.inz
    iDq.outBBBB -> iCc.inXx
    iz.outXx -> iz.inCc
    iz.outmm -> iBBAa.inoO
    iBBAa.outc -> iq.inBB
    iq.outn -> iCc.inq
    ipp.outBBBB -> iiI.inXx
    iBBBB.outBBBB -> iBBAa.inXx
    iBBAa.outBravo -> iq.inz
    iEEe.outBravo -> iz.inz
    iBBBB.outmm -> ipp.inoO
    iBBBB.outn -> iBBBB.inq
    iiI.outBBBB -> iiI.inXx
    iiI.outc -> iq.inBB
    iBBAa.outkilo -> iiI.inBBBB
    iBBAa.outn -> iDq.inq
    iDq.outXx -> iz.inCc
    iBBBB.outBBAa -> ipp.inrr
    iz.outBravo -> ipp.inz
    iq.outn -> iq.inq
    ipp.outBBAa -> iBBBB.inrr
    iq.outrr -> iEEe.inkilo
    iBBAa.outrr -> iCc.inkilo
    iEEe.outBBAa -> iBBBB.inrr
    ipp.outXx -> iCc.inCc
    iBBBB.outBBBB -> iiI.inXx
    iBBAa.outXx -> iBBAa.inCc
    iq.outkilo -> iEEe.inBBBB
  }
  connections Ggg {
    iz.outrr -> iq.inkilo
    iEEe.outc -> iEEe.inBB
    iq.outc -> iBBAa.inBB
    iz.outc -> iCc.inBB
    iz.outkilo -> iz.inBBBB
    ipp.outmm -> iiI.inoO
    iBBAa.outc -> iCc.inBB
    iBBBB.outXx -> iiI.inCc
    iBBBB.outmm -> iBBBB.inoO
    iiI.outkilo -> iBBBB.inBBBB
    iEEe.outkilo -> iiI.inBBBB
    iBBBB.outBBAa -> iz.inrr
    iq.outBravo -> iz.inz
    iiI.outkilo -> iz.inBBBB
    iq.outXx -> iBBBB.inCc
    iDq.outBravo -> iBBBB.inz
    iDq.outBBAa -> iBBAa.inrr
    iiI.outmm -> iBBBB.inoO
    iz.outkilo -> iCc.inBBBB
    ipp.outrr -> iz.inkilo
    iDq.outn -> iq.inq
    iiI.outmm -> iz.inoO
    iEEe.outkilo -> iq.inBBBB
    iDq.outBBAa -> ipp.inrr
    iDq.outrr -> iBBAa.inkilo
    iiI.outBravo -> iq.inz
    iBBAa.outXx -> iEEe.inCc
    iiI.outBBBB -> iz.inXx
    iEEe.outrr -> iBBBB.inkilo
    iiI.outkilo -> iBBAa.inBBBB
    iq.outBravo -> iEEe.inz
    iCc.outn -> iz.inq
    iz.outkilo -> iBBBB.inBBBB
    iEEe.outBravo -> ipp.inz
    iq.outrr -> iiI.inkilo
    iEEe.outn -> iq.inq
    iEEe.outBBBB -> iq.inXx
    iiI.outXx -> iBBBB.inCc
    iDq.outBravo -> iiI.inz
    iBBBB.outkilo -> iz.inBBBB
  }
}
