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
  connections GCc {
    iAaAa.outBBAa[3] -> iDq.inq[2]
    iDq.outmm[2] -> iXx.inkilo[0]
    iff.outrr[0] -> iff.inoO[1]
    if_x.outBravo[3] -> iyy.inoO[0]
    iww.outBravo[0] -> imm.inXx[1]
    iEEe.outkilo[0] -> iww.inBBBB[1]
    iXx.outXx[1] -> if_x.inCc[2]
    if_x.outBBAa[1] -> imm.inBB[2]
    imm.outc[1] -> iyy.inrr[1]
    iff.outBBAa[2] -> iDq.inoO[2]
    iDq.outn[0] -> iXx.inkilo[1]
    iXx.outBravo[0] -> iyy.inkilo[1]
    iff.outkilo[1] -> imm.inBB[0]
    iEEe.outBravo[1] -> iDq.inCc[2]
    iAaAa.outc[0] -> iEEe.inq[2]
    iAaAa.outkilo[0] -> iww.inoO[1]
    iDq.outrr[1] -> imm.inoO[1]
    iyy.outBBAa[3] -> iAaAa.inCc[0]
    iyy.outmm[0] -> iXx.inBB[1]
    iyy.outn[1] -> iww.inBBBB[0]
    iEEe.outn[1] -> iXx.inBB[0]
  }
  connections Gf_x {
    iEEe.outc[3] -> iXx.inCc[2]
    iAaAa.outBravo[3] -> imm.inXx[2]
    iEEe.outrr[1] -> iDq.inz[0]
    iXx.outBBBB[0] -> iDq.inBB[0]
    iww.outc[3] -> if_x.inkilo[1]
    iDq.outkilo[3] -> iEEe.inq[1]
    iEEe.outXx[0] -> imm.inXx[0]
    iXx.outBBAa[0] -> iDq.inkilo[1]
    imm.outXx[3] -> iff.inBB[1]
    iff.outc[2] -> iyy.inBBBB[2]
    iAaAa.outBBBB[3] -> iyy.inq[0]
    imm.outkilo[3] -> iEEe.inrr[2]
    if_x.outmm[3] -> if_x.inBB[1]
    iww.outXx[3] -> iww.inCc[0]
    if_x.outXx[0] -> iXx.inXx[0]
    if_x.outn[0] -> iXx.inBB[2]
    iAaAa.outn[2] -> if_x.inkilo[2]
    iww.outBBBB[0] -> if_x.inkilo[1]
    iyy.outc[0] -> iXx.inoO[0]
    iww.outkilo[1] -> if_x.inrr[1]
  }
  connections Gt1 {
    iyy.outrr[3] -> if_x.inCc[2]
    imm.outBBAa[1] -> iww.inoO[2]
    iAaAa.outrr[1] -> iDq.inCc[0]
    iww.outBBAa[3] -> iww.inoO[2]
    iyy.outBBBB[3] -> iff.inBBBB[1]
    iff.outn[3] -> iXx.inq[0]
    iyy.outXx[2] -> iww.inXx[1]
    if_x.outkilo[3] -> if_x.inoO[0]
    iww.outrr[2] -> iDq.inBB[1]
    iXx.outc[1] -> iAaAa.inCc[0]
    iXx.outmm[0] -> iww.inBBBB[2]
    iAaAa.outXx[1] -> iyy.inCc[2]
    imm.outn[3] -> iDq.inz[1]
    iAaAa.outmm[0] -> iDq.inrr[1]
    iDq.outBBBB[3] -> iAaAa.inXx[1]
    iEEe.outmm[0] -> iww.inq[2]
    iXx.outrr[0] -> iEEe.inq[0]
    imm.outBravo[2] -> iww.inBB[0]
    iDq.outc[2] -> imm.inoO[1]
    iff.outBravo[2] -> imm.inq[1]
  }
  connections Gc {
    if_x.outc[0] -> iEEe.inoO[0]
    imm.outBBBB[1] -> iff.inq[1]
    if_x.outrr[0] -> iyy.inBB[1]
    iDq.outBravo[3] -> if_x.inoO[2]
    iXx.outkilo[1] -> iAaAa.inz[2]
    iyy.outBravo[2] -> imm.inrr[1]
    imm.outmm[3] -> iww.inoO[2]
    imm.outrr[0] -> iXx.inz[1]
    if_x.outBBBB[2] -> if_x.inBB[0]
    iDq.outXx[2] -> iEEe.inz[2]
    iww.outmm[3] -> iAaAa.inkilo[2]
    iDq.outBBAa[3] -> iff.inXx[2]
    iff.outmm[1] -> iyy.inBBBB[0]
    iEEe.outBBBB[2] -> iEEe.inXx[2]
    iyy.outkilo[2] -> imm.inq[1]
    iff.outBBBB[3] -> iEEe.inBBBB[2]
    iww.outn[1] -> iff.inkilo[1]
    iEEe.outBBAa[2] -> iyy.inq[0]
    iXx.outn[1] -> iDq.inz[0]
    iff.outXx[1] -> iXx.inq[2]
  }
}
