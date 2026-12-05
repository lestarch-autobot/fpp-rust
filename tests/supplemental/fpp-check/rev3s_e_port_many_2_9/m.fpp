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
  connections GBBBB {
    iww.outXx -> iff.inoO
    iEEe.outmm -> iXx.inBB
    iff.outBBAa -> imm.inCc
    imm.outBBBB -> iXx.inz
    iDq.outmm -> if_x.inz
    iEEe.outkilo -> iEEe.inz
    iEEe.outrr -> iDq.inrr
    iEEe.outmm -> iff.inz
    imm.outc -> iww.inkilo
    iXx.outBBAa -> iff.inrr
    iff.outkilo -> imm.inz
    imm.outBBBB -> iEEe.inrr
    iXx.outXx -> iww.inoO
    iEEe.outXx -> if_x.inBBBB
    iww.outmm -> iDq.inBBBB
    iyy.outXx -> if_x.inBB
    iyy.outBBBB -> imm.inXx
    iXx.outmm -> iww.inz
    iAaAa.outkilo -> if_x.inoO
    iDq.outrr -> imm.inq
    iAaAa.outkilo -> iyy.inkilo
    iff.outBBBB -> iEEe.inz
    iDq.outc -> if_x.inoO
    iww.outBBBB -> iyy.inq
    iDq.outBBAa -> iDq.inXx
    iAaAa.outBBBB -> iff.inkilo
    iyy.outrr -> iEEe.inBBBB
    if_x.outn -> iff.inBB
    iAaAa.outrr -> if_x.inoO
    iww.outrr -> iff.inkilo
    iAaAa.outBBBB -> iyy.inXx
    iyy.outBBAa -> if_x.inz
    iAaAa.outBravo -> iAaAa.inz
    iyy.outn -> iAaAa.inBBBB
    imm.outrr -> iww.inXx
    iXx.outc -> iDq.inkilo
    iEEe.outn -> iDq.inz
    iAaAa.outn -> iEEe.inBB
    imm.outmm -> iAaAa.inz
    iXx.outkilo -> iAaAa.inkilo
    iXx.outmm -> iEEe.inq
    imm.outBBAa -> if_x.inXx
    imm.outBravo -> iyy.inkilo
    iyy.outn -> iXx.inrr
    iff.outXx -> iww.inBB
    if_x.outBravo -> iff.inBB
    iyy.outBravo -> iDq.inBB
    iyy.outBBAa -> imm.inCc
    iAaAa.outBBAa -> iXx.inCc
    iAaAa.outBBBB -> imm.inXx
    imm.outkilo -> iDq.inrr
    iAaAa.outrr -> iww.inq
    iww.outmm -> iXx.inBB
    iXx.outn -> iAaAa.inBB
    imm.outn -> iff.inBB
    iyy.outXx -> if_x.inoO
    iyy.outmm -> iyy.inBBBB
    if_x.outn -> iAaAa.inrr
    iww.outrr -> iyy.inXx
    iww.outrr -> if_x.inXx
    iXx.outrr -> iDq.inBBBB
  }
  connections GoO {
    iDq.outkilo -> iww.inXx
    iff.outBBAa -> imm.inkilo
    iyy.outc -> iEEe.inq
    iXx.outBravo -> iDq.inXx
    iDq.outrr -> iff.inCc
    if_x.outXx -> iww.inBBBB
    iyy.outBravo -> if_x.inCc
    iww.outBravo -> iww.inCc
    imm.outrr -> imm.inBB
    imm.outc -> iXx.inrr
    iff.outXx -> iyy.inXx
    iEEe.outBBBB -> iww.inrr
    if_x.outrr -> iDq.inBBBB
    iDq.outBBBB -> if_x.inkilo
    iww.outn -> iyy.inoO
    iyy.outBBBB -> imm.inz
    if_x.outmm -> iXx.inXx
    iDq.outkilo -> iDq.inBBBB
    iff.outBBBB -> iDq.inz
    iEEe.outmm -> if_x.inz
    iAaAa.outmm -> iyy.inCc
    iyy.outkilo -> iEEe.inXx
    iDq.outrr -> imm.inXx
    iff.outBravo -> iww.inBB
    iAaAa.outc -> iff.inBBBB
    iEEe.outBBAa -> imm.inXx
    iww.outmm -> iAaAa.inCc
    iXx.outBBBB -> iXx.inkilo
    iAaAa.outXx -> iww.inoO
    iAaAa.outBBAa -> imm.inrr
    iff.outrr -> iXx.inq
    imm.outmm -> iyy.inoO
    iXx.outBBAa -> iww.inrr
    iyy.outBBBB -> imm.inCc
    iyy.outn -> iAaAa.inq
    imm.outXx -> iww.inrr
    iEEe.outn -> iXx.inBB
    iww.outBBAa -> iff.inz
    iww.outkilo -> iAaAa.inrr
    if_x.outc -> iEEe.inBB
    iDq.outXx -> iff.inq
    iww.outc -> iDq.inBBBB
    iww.outBBBB -> iEEe.inBBBB
    iff.outXx -> imm.inkilo
    iXx.outmm -> iXx.inoO
    if_x.outkilo -> iyy.inoO
    if_x.outc -> if_x.inkilo
    iEEe.outn -> iAaAa.inBBBB
    if_x.outrr -> imm.inz
    iff.outc -> iyy.inBBBB
    iww.outn -> imm.inCc
    iXx.outXx -> iAaAa.inBBBB
    iXx.outn -> iEEe.inCc
    iff.outBBAa -> iXx.inrr
    iDq.outn -> iDq.inrr
    imm.outXx -> iAaAa.inoO
    iEEe.outkilo -> imm.inXx
    iEEe.outc -> iyy.inoO
    if_x.outmm -> iff.inXx
    iAaAa.outXx -> iyy.inz
    if_x.outc -> iww.inoO
  }
  connections Grr {
    if_x.outkilo -> iEEe.inXx
    iEEe.outrr -> iDq.inXx
    if_x.outXx -> imm.inkilo
    iDq.outXx -> iyy.inXx
    iAaAa.outkilo -> iEEe.inBBBB
    iEEe.outBravo -> iXx.inBB
    iff.outBravo -> iXx.inoO
    iXx.outn -> imm.inBB
    if_x.outBBBB -> iww.inkilo
    iEEe.outBravo -> iXx.inXx
    iww.outc -> iXx.inq
    imm.outc -> if_x.inBBBB
    iXx.outkilo -> iDq.inq
    if_x.outrr -> imm.inXx
    iDq.outBBAa -> iXx.inkilo
    iXx.outc -> iEEe.inz
    iyy.outXx -> if_x.inz
    iDq.outkilo -> iEEe.inCc
    iyy.outkilo -> iww.inz
    if_x.outBBAa -> imm.inkilo
    iyy.outmm -> if_x.inXx
    if_x.outBBAa -> iAaAa.inq
    iyy.outc -> imm.inq
    iff.outkilo -> iff.inkilo
    iEEe.outc -> imm.inCc
    iXx.outrr -> iww.inq
    if_x.outmm -> iww.inoO
    iff.outBravo -> imm.inkilo
    imm.outmm -> iww.inBB
    iyy.outrr -> iff.inz
    iww.outn -> imm.inkilo
    iAaAa.outBBAa -> iff.inrr
    iXx.outc -> if_x.inBB
    iww.outBBBB -> iyy.inCc
    iDq.outc -> imm.inrr
    iAaAa.outBravo -> iEEe.inBBBB
    iDq.outBBAa -> iEEe.inBB
    iEEe.outrr -> iAaAa.inBB
    iAaAa.outXx -> imm.inkilo
    iff.outc -> imm.inz
    imm.outBBBB -> iEEe.inoO
    iDq.outBBBB -> imm.inq
    iDq.outBravo -> iEEe.inrr
    iDq.outXx -> iff.inq
    iff.outkilo -> iww.inq
    iDq.outBravo -> iww.inXx
    iyy.outBBAa -> iXx.inCc
    iww.outc -> iyy.inz
    iww.outkilo -> iDq.inq
    if_x.outBravo -> imm.inXx
    iEEe.outkilo -> iff.inBBBB
    iAaAa.outrr -> iAaAa.inBB
    iEEe.outBBAa -> imm.inq
    iXx.outXx -> iEEe.inBB
    iAaAa.outmm -> iXx.inkilo
    iAaAa.outmm -> imm.inz
    iff.outc -> imm.inBBBB
    iEEe.outBBAa -> imm.inBBBB
    iDq.outBBBB -> if_x.inBB
    iXx.outrr -> iww.inz
    iXx.outBravo -> if_x.inoO
  }
  connections GBravo {
    iAaAa.outn -> iyy.inq
    iDq.outc -> iff.inoO
    iEEe.outXx -> iEEe.inBB
    iXx.outkilo -> iww.inkilo
    iyy.outkilo -> iww.inrr
    iAaAa.outBravo -> iww.inoO
    iyy.outmm -> iff.inrr
    iff.outn -> iff.inCc
    iyy.outBravo -> iXx.inBBBB
    iww.outXx -> imm.inXx
    iEEe.outBBBB -> imm.inXx
    iww.outBravo -> iXx.inkilo
    iEEe.outBBBB -> if_x.inoO
    if_x.outBBBB -> iyy.inoO
    imm.outrr -> if_x.inoO
    iff.outmm -> iDq.inq
    imm.outXx -> iyy.inq
    iff.outBBBB -> iXx.inrr
    iyy.outrr -> iff.inBB
    iAaAa.outc -> iXx.inrr
    iEEe.outXx -> iDq.inoO
    imm.outBravo -> iff.inrr
    imm.outn -> if_x.inBBBB
    imm.outkilo -> iEEe.inCc
    if_x.outBBAa -> iww.inkilo
    iAaAa.outc -> iff.inCc
    iDq.outmm -> iDq.inrr
    iww.outkilo -> iXx.inrr
    iff.outmm -> iDq.inkilo
    iDq.outn -> iXx.inBB
    iww.outBravo -> iEEe.inBB
    if_x.outBravo -> imm.inrr
    imm.outBBAa -> iXx.inrr
    iEEe.outc -> iXx.inrr
    imm.outBravo -> if_x.inBB
    iDq.outBravo -> imm.inXx
    if_x.outXx -> iXx.inrr
    iXx.outBBBB -> imm.inz
    iDq.outmm -> iEEe.inkilo
    iff.outmm -> iEEe.inq
    if_x.outkilo -> iDq.inq
    iff.outn -> iww.inrr
    iff.outrr -> imm.inoO
    if_x.outBBBB -> iww.inoO
    imm.outn -> iEEe.inkilo
    iff.outrr -> if_x.inq
    iXx.outBravo -> imm.inq
    iww.outBBAa -> iXx.inoO
    iww.outBBAa -> iDq.inBBBB
    iDq.outn -> iDq.inkilo
    iff.outn -> imm.inkilo
    iEEe.outBravo -> if_x.inBBBB
    iXx.outBBAa -> iAaAa.inXx
    imm.outkilo -> if_x.inkilo
    iXx.outBBBB -> iff.inBBBB
    iAaAa.outn -> iEEe.inXx
    iyy.outc -> iDq.inCc
    if_x.outn -> iAaAa.inBBBB
    imm.outBBAa -> iww.inBBBB
    iww.outXx -> iEEe.inkilo
  }
}
