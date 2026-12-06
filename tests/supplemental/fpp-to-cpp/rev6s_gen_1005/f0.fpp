instance in_beta: Compz60 base id 0x1000 queue size 10
constant kkappa = [ { eps = 2.5, beta = 2.5, AaBB = 2.5, kappa = 2.5, gamma = 1 } ]
queued component Compz60 {
  sync input port pomi12: PortG
  event Evgamma severity activity high format "x"
  telemetry port tlmOut
  sync command CMDtau
  sync command CMDAaAa76
  telemetry Chomega: F32
  sync command CMDZ
  param get port prmGetOut
  telemetry Chnu15: string
  event port logOut
  product get port dpGet
  telemetry Chphi: I16
  sync input port pd67: [2] PortG
  async input port pBBAa64: [2] PortG
  telemetry Ch_a: F32
  sync command CMDx291
  product request port dpReq
  sync product recv port dpRecv
  sync command CMDtheta67
  sync command CMDx1152
  sync command CMDd
  sync command CMDBB37
  telemetry Chtau: string size 8
  sync command CMDgamma
  product record Recd: F32
  sync command CMD_a17
  telemetry Chups11: string
  telemetry Chx2: U32
  output port pg44: PortG
  sync command CMD_8
  telemetry Cheps: string size 8
  state machine instance smigamma: SMh29
  telemetry ChAa: bool
  event Eviota33 severity activity high format "x"
  sync command CMDomi55
  sync command CMDtheta25
  telemetry Chiota61: F32
  sync command CMDomega
  sync command CMDb
  telemetry Chtheta: string
  sync command CMDzeta14
  sync command CMDups
  state machine instance smiAa: SMh29
  telemetry Chtheta89: I16
  sync command CMD_a
  product send port dpSend
  guarded input port p__18: PortG
  sync command CMD_a44
  time get port timeGetOut
  telemetry ChZ60: U8
  event Ev_a36 severity activity high format "x"
  event Evb severity activity high format "x"
  state machine instance smieta: SMh29
  sync command CMDrho
  state machine instance smimu: SMh29
  command reg port cmdRegOut
  sync command CMDAaAa
  telemetry Chomi: string
  telemetry Chkappa72: I16
  sync command CMDg
  output port pkappa: [9] PortG
  telemetry Chsig20: bool
  telemetry Chrho: U32
  sync command CMDrho51
  telemetry Chlam: I16
  command recv port cmdIn
  telemetry ChBBAa: string size 8
  sync command CMDnu
  sync command CMDphi
  event Evphi14 severity activity high format "x"
  telemetry Chpi: U32
  telemetry Chg: bool
  telemetry ChAa42: bool
  state machine instance smiBBBB: SMh29
  telemetry ChBB98: string size 8
  sync command CMDeps31
  sync command CMDzeta71
  telemetry Chbeta1: bool
  sync command CMDc53
  telemetry Chc42: F32
  guarded input port pomega75: PortG
  sync input port pAaAa: PortG
  product container Contlam
  sync command CMDiota
  sync command CMDsig
  product container Contdelta27
  sync command CMDf
  telemetry Cheps87: bool
  command resp port cmdResponseOut
  telemetry Chx11: U32
  telemetry Chx239: U8
  sync command CMDdelta83
  text event port logTextOut
  telemetry Chpi14: I16
  sync command CMDomega28
  telemetry Cheta66: string size 8
  telemetry Cha57: I16
  telemetry ChBBBB: string size 8
  state machine instance smisig: SMh29
  telemetry Chx151: string size 8
  param set port prmSetOut
}
instance in_AaAa58: Compz60 base id 0x4000 queue size 10
instance in_AaAa: Compz60 base id 0x3000 queue size 10
port PortG(pchi95: U32)
instance in_nu33: Compz60 base id 0x5000 queue size 10
topology Topomega72 {
  instance in_AaAa58
  connections Gc57 {
    in_iota.pkappa -> in_AaAa.pBBAa64
    in_nu33.pkappa -> in_AaAa58.pd67
    in_beta.pkappa -> in_beta.pomi12
    in_AaAa58.pg44 -> in_iota.pAaAa
    in_iota.pg44 -> in_AaAa.pomi12
    in_AaAa.pg44 -> in_beta.pAaAa
    in_beta.pg44 -> in_AaAa58.pomega75
  }
  connections Ge86 {
    in_AaAa.pkappa -> in_AaAa.pomi12
    in_nu33.pkappa -> in_AaAa58.pAaAa
    in_nu33.pg44 -> in_nu33.pBBAa64
    in_beta.pkappa -> in_AaAa58.pAaAa
    in_AaAa58.pkappa -> in_AaAa58.p__18
    in_nu33.pkappa -> in_iota.pomi12
    in_beta.pkappa -> in_iota.p__18
  }
  connections Gg {
    in_beta.pkappa -> in_AaAa.pBBAa64
    in_iota.pkappa -> in_AaAa58.pomega75
  }
  instance in_iota
  instance in_beta
  instance in_AaAa
  connections GAaBB84 {
    in_nu33.pkappa -> in_nu33.pomega75
    in_nu33.pkappa -> in_beta.pomega75
  }
  instance in_nu33
  event connections instance in_AaAa { in_AaAa58 }
  connections Gtau {
    
  }
}
instance in_iota: Compz60 base id 0x2000 queue size 10
state machine SMh29 {
  signal stau
  signal sxi
  signal sb
  signal s__: string size 8
  action aZ35
  action ac
  action af65
  action atau
  action abeta50
  action aomega
  action anu
  action af
  action akappa1
  action af27
  action aiota30
  action af24
  action achi21
  action ax1061
  action a__
  action agamma68
  action api59
  action apsi66
  action axi29
  action az
  action aAaBB80
  action ax2
  action ad
  action atheta
  action aphi5
  action aeta
  action ax11
  action aiota
  action aa27
  action ag73
  action aphi
  action ae91
  action aups
  guard geps
  guard g_a
  initial enter Sx1134
  state Stheta34 {
    on stau enter Sf
    on s__ if geps do { ax2 } enter Sf.Sz19
  }
  choice Crho50 { if g_a do { af, aomega, ae91 } enter Sx1134 else enter Sf }
  state Sx1134 {
    on stau enter Stheta34
    on sxi enter Crho50
    on sb enter Stheta34
  }
  state Sf {
    initial do { aAaBB80, a__ } enter Sz19
    state Sz19 {
      on s__ enter Sx1134
    }
    on stau enter Sf.Sz19
    on s__ enter Stheta34
    entry do { ac }
  }
}
constant kBBAa8 = { x10 = { psi = 2 }, h = 0x10 }
