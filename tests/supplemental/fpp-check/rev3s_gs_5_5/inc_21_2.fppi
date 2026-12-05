  connections GLL {
    instCc.poutHk -> instff.pinc
    instff.poutpp -> instEcho9.pinmm
  }
  telemetry packets P {
    packet Pkrr id 14 group 0 { instww.Tldd, instww.TlAa, instCc.Tldd }
    packet PkAa id 88 group 1 { instCc.TlBBAa, instww.TlBBAa }
  } omit { instww.Tlj0, instXx.Tlc, instCc.Tlc, instCc.Tlj0, instXx.TlBBAa, instww.Tlc, instXx.TlAa, instXx.Tldd, instXx.Tlj0, instCc.TlAa }
