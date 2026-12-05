  connections GSs {
    instww.poutCc -> instff.pinAaAa
    instff.poutww -> instXx.pinc
    instCc.poutpp -> instEcho9.pinmm
  }
  connections Gv {
    instXx.poutCc -> instww.pinc
    instCc.poutpp -> instff.pinmm
    instEcho9.poutpp -> instww.pinAaAa
    instff.poutww -> instCc.pinAaAa
  }
