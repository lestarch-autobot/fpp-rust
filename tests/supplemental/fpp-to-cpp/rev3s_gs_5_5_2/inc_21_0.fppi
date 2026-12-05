  import Sub0
  instance instCc
  instance instff
  instance instXx
  instance instEcho9
  instance instww
  connections GBBAa {
    instEcho9.poutBBBB -> instww.pinc
  }
  connections Gq {
    instEcho9.poutCc -> instXx.pinc
    instXx.poutBBBB -> instXx.pinLL
    instXx.poutww -> instff.pinc
  }
