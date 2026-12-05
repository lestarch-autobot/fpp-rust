passive component Q {
  output port outXx: [2] Ports.P
  sync input port inq: [2] Ports.P
  output port outBBBB: [2] Ports.P
  sync input port inBB: [2] Ports.P
  sync input port inBBBB: [2] Ports.P
  sync input port inoO: [2] Ports.P
  sync input port inXx: [2] Ports.P
  output port outc: [2] Ports.P
  output port outrr: [2] Ports.P
  output port outBravo: [2] Ports.P
  output port outkilo: [2] Ports.P
  sync input port inz: [2] Ports.P
  sync input port inkilo: [2] Ports.P
  output port outBBAa: [2] Ports.P
  sync input port inCc: [2] Ports.P
  output port outn: [2] Ports.P
  sync input port inrr: [2] Ports.P
  output port outmm: [2] Ports.P
}
instance iDq: Q base id 1000
instance iXx: Q base id 2000
instance iww: Q base id 3000
instance iEEe: Q base id 4000
instance iAaAa: Q base id 5000
instance if_x: Q base id 6000
instance iyy: Q base id 7000
instance imm: Q base id 8000
instance iff: Q base id 9000
topology T {
  instance iDq
  instance iXx
  instance iww
  instance iEEe
  instance iAaAa
  instance if_x
  instance iyy
  instance imm
  instance iff
  connections Gpp {
    iff.outBravo[1] -> if_x.inXx
    iDq.outmm[1] -> iDq.inXx
    iyy.outBravo[1] -> iff.inkilo
    iyy.outBBBB[1] -> iEEe.inq
    iDq.outrr[1] -> iff.inCc
    iDq.outc[1] -> iff.inq
    imm.outn[1] -> iDq.inq
    iww.outmm[1] -> iAaAa.inBBBB
    iAaAa.outBravo[1] -> if_x.inXx
    iww.outmm[1] -> iEEe.inrr
    iww.outrr[1] -> iDq.inoO
    iEEe.outBBAa[1] -> iyy.inq
    iAaAa.outc[1] -> iEEe.inBB
    iDq.outmm[1] -> iXx.inkilo
    if_x.outBBBB[1] -> iXx.inBB
    iEEe.outrr[1] -> iyy.inz
    iff.outkilo[1] -> iDq.inBB
    iDq.outBBBB[1] -> iAaAa.inq
    iff.outrr[1] -> iAaAa.inoO
    iXx.outkilo[1] -> if_x.inoO
    iAaAa.outkilo[1] -> if_x.inBBBB
    iXx.outmm[1] -> iAaAa.inoO
    iDq.outkilo[1] -> if_x.inBB
    iww.outBBAa[1] -> imm.inCc
    iww.outrr[1] -> if_x.inBB
    iXx.outkilo[1] -> iXx.inXx
    iff.outBBAa[1] -> iDq.inCc
    iDq.outBBBB[1] -> iff.inq
    iDq.outkilo[1] -> if_x.inkilo
    iff.outXx[1] -> iff.inCc
    iEEe.outXx[1] -> iAaAa.inq
    iyy.outmm[1] -> iyy.inCc
    if_x.outBBAa[1] -> if_x.inoO
    iff.outmm[1] -> iyy.inrr
    iEEe.outn[1] -> iXx.inBB
    iEEe.outmm[1] -> iXx.inrr
    if_x.outrr[1] -> iyy.inoO
    iyy.outkilo[1] -> iff.inoO
    iAaAa.outBBAa[1] -> iXx.inBB
    iXx.outn[1] -> iyy.inz
    imm.outrr[1] -> iDq.inBBBB
  }
  connections GEcho9 {
    iDq.outn[1] -> iww.inXx
    iEEe.outBBBB[1] -> iEEe.inCc
    if_x.outn[1] -> iff.inXx
    iAaAa.outkilo[1] -> iEEe.inBB
    iXx.outBBBB[1] -> iDq.inBBBB
    iEEe.outc[1] -> iXx.inkilo
    iDq.outBravo[1] -> if_x.inq
    iff.outrr[1] -> imm.inCc
    iAaAa.outmm[1] -> imm.inkilo
    iAaAa.outrr[1] -> iEEe.inkilo
    imm.outXx[1] -> iXx.inoO
    iXx.outc[1] -> if_x.inrr
    iEEe.outkilo[1] -> iXx.inoO
    if_x.outrr[1] -> iff.inoO
    iAaAa.outn[1] -> if_x.inXx
    imm.outkilo[1] -> iyy.inoO
    imm.outn[1] -> iDq.inrr
    imm.outrr[1] -> imm.inz
    imm.outc[1] -> iww.inoO
    iXx.outXx[1] -> iDq.inrr
    if_x.outc[1] -> iyy.inCc
    iff.outn[1] -> imm.inrr
    iEEe.outBBBB[1] -> iyy.inBBBB
    iXx.outrr[1] -> iyy.inkilo
    imm.outXx[1] -> if_x.inoO
    iww.outBravo[1] -> iAaAa.inXx
    iff.outBBBB[1] -> iff.inz
    iyy.outn[1] -> iyy.inq
    iDq.outc[1] -> if_x.inoO
    iXx.outBravo[1] -> iXx.inkilo
    iEEe.outc[1] -> iEEe.inBB
    iXx.outmm[1] -> iff.inkilo
    iAaAa.outXx[1] -> iEEe.inoO
    imm.outkilo[1] -> iww.inoO
    iAaAa.outmm[1] -> imm.inXx
    iEEe.outBravo[1] -> iEEe.inkilo
    iww.outBBAa[1] -> iff.inkilo
    iEEe.outXx[1] -> imm.inoO
    iEEe.outmm[1] -> iAaAa.inrr
    iyy.outBBAa[1] -> iyy.inBBBB
    iww.outXx[1] -> iDq.inq
  }
  connections GAaBB {
    imm.outmm[1] -> iAaAa.inq
    if_x.outn[1] -> iww.inz
    iEEe.outkilo[1] -> if_x.inkilo
    iff.outn[1] -> iXx.inrr
    iyy.outrr[1] -> iEEe.inBBBB
    iEEe.outBBAa[1] -> iDq.inkilo
    iEEe.outn[1] -> iDq.inBBBB
    if_x.outkilo[1] -> iXx.inz
    iDq.outBBAa[1] -> iyy.inXx
    iyy.outc[1] -> iyy.inz
    iww.outc[1] -> iff.inBBBB
    iff.outc[1] -> imm.inq
    imm.outBBBB[1] -> iff.inoO
    iww.outc[1] -> imm.inq
    iyy.outc[1] -> imm.inkilo
    iyy.outn[1] -> iEEe.inXx
    iyy.outkilo[1] -> iww.inBB
    if_x.outmm[1] -> if_x.inq
    iDq.outBravo[1] -> imm.inoO
    iww.outXx[1] -> iww.inkilo
    iww.outn[1] -> iww.inkilo
    iXx.outBBBB[1] -> iww.inq
    iff.outXx[1] -> iff.inBB
    iAaAa.outBBBB[1] -> iww.inrr
    iww.outkilo[1] -> iXx.inXx
    iff.outBBBB[1] -> iff.inBB
    if_x.outXx[1] -> iff.inz
    iXx.outc[1] -> iww.inCc
    iDq.outn[1] -> iXx.inq
    iyy.outXx[1] -> iAaAa.inBBBB
    iww.outBBBB[1] -> iww.inz
    iXx.outBravo[1] -> iXx.inBB
    if_x.outBravo[1] -> iff.inBBBB
    iAaAa.outBBAa[1] -> iXx.inXx
    if_x.outkilo[1] -> iff.inXx
    iff.outkilo[1] -> iff.inXx
    if_x.outBravo[1] -> iXx.inBB
    iXx.outXx[1] -> iAaAa.inz
    iEEe.outrr[1] -> iXx.inq
    iAaAa.outc[1] -> imm.inoO
  }
  connections GiI {
    iAaAa.outXx[1] -> iEEe.inBB
    iDq.outXx[1] -> if_x.inz
    iAaAa.outrr[1] -> imm.inkilo
    imm.outmm[1] -> iww.inkilo
    iAaAa.outn[1] -> imm.inz
    iEEe.outBravo[1] -> iEEe.inBB
    iww.outn[1] -> iff.inkilo
    iXx.outBBAa[1] -> iEEe.inz
    iXx.outBBAa[1] -> iDq.inkilo
    iAaAa.outBBBB[1] -> iyy.inoO
    imm.outBravo[1] -> iXx.inrr
    if_x.outBBBB[1] -> iDq.inz
    iff.outBBAa[1] -> imm.inq
    iyy.outrr[1] -> if_x.inz
    imm.outBBAa[1] -> iww.inBBBB
    imm.outBBBB[1] -> iDq.inBB
    if_x.outmm[1] -> iyy.inBB
    iDq.outXx[1] -> iAaAa.inoO
    if_x.outBBAa[1] -> iyy.inCc
    iyy.outBBAa[1] -> iDq.inrr
    imm.outBBAa[1] -> iAaAa.inz
    imm.outBravo[1] -> iDq.inoO
    iyy.outBBBB[1] -> if_x.inBB
    iff.outBravo[1] -> if_x.inXx
    iAaAa.outBravo[1] -> iAaAa.inkilo
    iDq.outrr[1] -> imm.inXx
    if_x.outc[1] -> iww.inoO
    iww.outBBBB[1] -> iDq.inz
    iff.outc[1] -> iAaAa.inBB
    iDq.outBBAa[1] -> iEEe.inoO
    iyy.outXx[1] -> imm.inrr
    iyy.outmm[1] -> iyy.inCc
    iXx.outrr[1] -> iEEe.inkilo
    imm.outc[1] -> iAaAa.inq
    if_x.outXx[1] -> if_x.inz
    iXx.outn[1] -> imm.inCc
    iww.outkilo[1] -> iEEe.inoO
    iww.outBravo[1] -> iww.inrr
    iff.outmm[1] -> iEEe.inrr
    iyy.outBravo[1] -> imm.inXx
  }
}
