instance in_eps: Compe base id 0x23000 queue size 10
instance in_b: Compzeta base id 0x9000 queue size 10 stack size 1024 priority 6
instance in_rho71: Compzeta base id 0x16000 queue size 10 stack size 1024 priority 6
instance in_g53: CompAaBB base id 0x26000
instance in_theta: Compzeta base id 0x43000 queue size 10 stack size 1024 priority 3
queued component Compz {
  product container Contiota15
  output port px1049: [5] PortG
  param Prmlam13: U32
  product container Contchi31
  output port pAaBB: PortG
  telemetry Chxi62: string size 8
  telemetry ChAa16: string size 8
  sync command CMDbeta
  telemetry Chdelta70: bool
  sync product recv port dpRecv
  event Evomega severity activity high format "x"
  sync command CMD__
  command reg port cmdRegOut
  event Evc47 severity activity high format "x"
  state machine instance smib37: SMzeta
  guarded input port px1: [5] PortG
  telemetry Chx1016: string
  async input port p_: [5] PortG
  product send port dpSend
  sync command CMDups
  param set port prmSetOut
  sync command CMDBB53
  event Evpsi severity activity high format "x"
  telemetry Che: U8
  sync input port p_47: [5] PortG
  param Prmiota: U32
  product get port dpGet
  sync command CMDx1046
  sync command CMDa77
  event port logOut
  event Evx10 severity activity high format "x"
  event Evlam39 severity activity high format "x"
  telemetry Chkappa7: I16
  output port palpha10: [2] PortG
  guarded input port pphi68: [9] PortG
  output port palpha: [9] PortG
  guarded input port pphi15: [2] PortG
  sync command CMDbeta6
  time get port timeGetOut
  telemetry Cheps: F32
  sync command CMDAaAa
  async input port pbeta: PortG
  product container Contnu
  product container Contomi99
  product container Contxi21
  product request port dpReq
  param Prmchi: U32
  param get port prmGetOut
  param Prmomega: U32
  telemetry port tlmOut
  text event port logTextOut
  command recv port cmdIn
  command resp port cmdResponseOut
  param Prmnu89: U32
  telemetry Ch__55: I16
  product record Recdelta34: string
  sync command CMDrho
  output port psig10: [5] PortG
  telemetry Chf99: bool
  product record Rec_a: string size 8
  output port ppsi53: [2] PortG
}
instance in_alpha: Compe base id 0x3000 queue size 10
instance in_beta12: Compe base id 0x3d000 queue size 10
instance in_omega: Compz base id 0xc000 queue size 10
port PortG()
instance in_AaAa: Compg63 base id 0x18000 queue size 10
instance in_a36: Compzeta base id 0x4d000 queue size 10 stack size 1024 priority 9
instance in_omega10: Compz base id 0x1e000 queue size 10
instance in_d67: Compz base id 0x3f000 queue size 10
instance in_iota31: Compz base id 0xd000 queue size 10
state machine SMzeta {
  signal slam47
  signal sb: U32
  signal sbeta
  signal sh
  signal snu
  signal sx2: U32
  signal sx10
  signal seta: bool
  signal seps
  signal szeta21: U8
  signal salpha98: string size 8
  action aAaAa27
  guard gdelta23
  initial do { aAaAa27 } enter Spsi
  choice Ch71 { if gdelta23 enter Spsi else do { aAaAa27, aAaAa27 } enter Spsi.CBB }
  choice Ceta { if gdelta23 do { aAaAa27, aAaAa27 } enter Spsi else do { aAaAa27 } enter Spsi.Cbeta14 }
  state Spsi {
    initial do { aAaAa27, aAaAa27, aAaAa27 } enter Sxi11
    choice CBB { if gdelta23 do { aAaAa27, aAaAa27 } enter Spsi.Sxi11 else do { aAaAa27 } enter Spsi }
    choice Cbeta14 { if gdelta23 enter Spsi.Sxi11 else enter Ch71 }
    state Sxi11 {
      on slam47 enter Somi
      on seta if gdelta23 enter Spsi
      on szeta21 enter Somega93
      on sx2 do { aAaAa27, aAaAa27, aAaAa27 } enter Spsi.Sxi11
      on sh do { aAaAa27, aAaAa27, aAaAa27 } enter Somega93
      on sx10 if gdelta23 enter Somega93
      on salpha98 do { aAaAa27, aAaAa27, aAaAa27 } enter Spsi
      on sbeta if gdelta23 enter Spsi
      on snu enter Spsi.Sxi11
    }
    choice Ce16 { if gdelta23 enter Somi else enter Ckappa60 }
    on slam47 enter Spsi.Sxi11
    on sb enter CZ
    exit do { aAaAa27 }
  }
  choice Cx11 { if gdelta23 enter Spsi.Sxi11 else enter Crho }
  choice Ckappa60 { if gdelta23 enter Somega93 else enter Cx11 }
  state Somega93 {
    on sx10 if gdelta23 do { aAaAa27, aAaAa27, aAaAa27 } enter Spsi.Sxi11
    on seps if gdelta23 enter Spsi.Sxi11
    on sx2 enter Spsi
    on snu enter Somega93
    on sh do { aAaAa27 }
    on sbeta do { aAaAa27 } enter Somega93
    on szeta21 do { aAaAa27 } enter Somi
    on salpha98 do { aAaAa27, aAaAa27, aAaAa27 } enter Somega93
    exit do { aAaAa27 }
  }
  choice Crho { if gdelta23 do { aAaAa27, aAaAa27, aAaAa27 } enter Spsi else enter Ceta }
  choice CZ { if gdelta23 enter Somega93 else do { aAaAa27, aAaAa27, aAaAa27 } enter Spsi.Ce16 }
  state Somi {
    on slam47 enter Somega93
  }
}
instance in__a: Compzeta base id 0x25000 queue size 10 stack size 1024 priority 6
instance in_BBAa71: Compe base id 0x1f000 queue size 10
instance in__: Compzeta base id 0x21000 queue size 10 stack size 1024 priority 1
instance in_h: Compzeta base id 0x1d000 queue size 10 stack size 1024 priority 5
instance in_z76: Compg63 base id 0x4a000 queue size 10
instance in_zeta9: Compg63 base id 0x8000 queue size 10
instance in_kappa: Compe base id 0x28000 queue size 10
instance in_ups24: CompAaBB base id 0x37000
instance in_x218: Compg63 base id 0x4c000 queue size 10
instance in_phi: Compz base id 0x31000 queue size 10
instance in_xi: Compe base id 0x7000 queue size 10
constant kbeta22 = 1
instance in_BB: Compe base id 0x20000 queue size 10
instance in_sig: Compe base id 0x49000 queue size 10
instance in_eps4: Compzeta base id 0x48000 queue size 10 stack size 1024 priority 1
instance in_eta: Compe base id 0x47000 queue size 10
instance in_b25: Compzeta base id 0x15000 queue size 10 stack size 1024 priority 6
instance in_ups95: Compe base id 0x3b000 queue size 10
instance in_mu75: Compe base id 0x2d000 queue size 10
instance in_x1155: Compg63 base id 0x30000 queue size 10
instance in_omi: Compz base id 0xa000 queue size 10
instance in_BB48: CompAaBB base id 0x41000
active component Compzeta {
  product container Conta
  guarded input port pups: [9] PortG
  command resp port cmdResponseOut
  param Prmgamma11: U32
  product container Contb
  time get port timeGetOut
  product container Contxi41
  async command CMDf31
  sync input port pAaAa54: [2] PortG
  async input port pxi: PortG
  product record Recalpha: U8
  output port pZ: PortG
  output port pb30: [5] PortG
  guarded input port psig90: PortG
  async command CMDlam61
  output port p_20: PortG
  telemetry Ch_a7: I16
  param PrmAaAa64: U32
  command reg port cmdRegOut
  telemetry Ch__18: string
  async command CMDg23
  product send port dpSend
  sync input port ppsi17: [5] PortG
  sync input port pomi: [5] PortG
  output port pxi14: [5] PortG
  param Prmmu95: U32
  product record Recrho: U32
  telemetry Chgamma29: bool
  param Prme27: U32
  async input port ptheta43: [2] PortG
  product record Recomi63: string size 8
  guarded input port pchi73: [9] PortG
  output port ph: [9] PortG
  param Prm_: U32
  event port logOut
  telemetry Chx2: string size 8
  sync input port pxi53: PortG
  async command CMDzeta
  output port p_25: [5] PortG
  product record Recbeta89: string
  output port px259: [2] PortG
  async command CMDf65
  guarded input port pmu: [9] PortG
  output port px142: [9] PortG
  command recv port cmdIn
  output port plam: PortG
  product record Reczeta57: U8
  product container Conttau79
  async input port ph72: [2] PortG
  param get port prmGetOut
  guarded input port pnu43: [5] PortG
  async command CMDtheta8
  param Prm_a79: U32
  async input port prho99: [2] PortG
  param PrmBBBB98: U32
  product container Cont__
  param set port prmSetOut
  product get port dpGet
  output port p__96: [9] PortG
  param PrmBBBB66: U32
  output port pAa: [2] PortG
  sync input port palpha96: [5] PortG
  async command CMD_17
  product container Conte
  sync product recv port dpRecv
  sync input port pups22: [5] PortG
  output port px162: [9] PortG
  sync input port pdelta83: [2] PortG
  output port pa29: [9] PortG
  async command CMDAa48
  product request port dpReq
  telemetry port tlmOut
  product container Conteta
  product container Contc69
  async input port palpha45: [5] PortG
  product container Contx10
  guarded input port pgamma77: [9] PortG
  telemetry Chb: F32
  guarded input port psig: PortG
  output port pBBBB: [5] PortG
  async command CMDpi58
  sync input port ptheta40: [2] PortG
  output port pg: PortG
  sync input port px1065: [5] PortG
  sync input port prho: PortG
  param PrmBB: U32
  output port ppi: [2] PortG
  event Evtau34 severity activity high format "x"
  event EvAa severity activity high format "x"
  guarded input port prho82: [9] PortG
  output port pomega: [5] PortG
  text event port logTextOut
}
instance in_pi: Compz base id 0x6000 queue size 10
topology Topphi81 {
  instance in_h54
  instance in_chi81
}
instance in_BBBB: CompAaBB base id 0x2a000
instance in_phi62: Compzeta base id 0x35000 queue size 10 stack size 1024 priority 4
instance in_g24: Compzeta base id 0x1b000 queue size 10 stack size 1024 priority 4
instance in_delta73: Compe base id 0x3a000 queue size 10
instance in_BB29: Compg63 base id 0x34000 queue size 10
constant kkappa5 = [ { BBBB = 3, alpha = 3 } ]
instance in_psi63: Compe base id 0x40000 queue size 10
instance in_sig0: CompAaBB base id 0x3c000
instance in_Z21: Compzeta base id 0x33000 queue size 10 stack size 1024 priority 3
instance in_g: Compzeta base id 0x4b000 queue size 10 stack size 1024 priority 3
instance in_theta71: Compe base id 0x3e000 queue size 10
instance in_h19: CompAaBB base id 0x38000
instance in_phi51: CompAaBB base id 0x32000
instance in_theta36: Compg63 base id 0x14000 queue size 10
instance in_mu2: Compz base id 0x1a000 queue size 10
passive component CompAaBB {
  param Prmeps: U32
  sync command CMD_
  sync command CMDh
  telemetry Chzeta: U32
  sync command CMDomega53
  param Prme: U32
  telemetry Chlam: string size 8
  telemetry Chsig32: bool
  sync command CMDx167
  sync command CMDg
  param get port prmGetOut
  telemetry Chrho66: U8
  product get port dpGet
  telemetry Chxi: string
  telemetry Chrho: I16
  telemetry Chomega98: U8
  product send port dpSend
  sync command CMDchi
  command resp port cmdResponseOut
  param Prmsig77: U32
  sync command CMDgamma7
  telemetry Chtheta28: string size 8
  sync command CMDg64
  param Prmdelta: U32
  param set port prmSetOut
  product container Contx1075
  telemetry Chdelta: string
  sync command CMDsig88
  sync command CMDz89
  sync command CMDf
  param Prmtau: U32
  telemetry ChZ93: string
  event Evalpha24 severity activity high format "x"
  sync command CMDgamma78
  sync command CMDBB
  telemetry ChAaAa: F32
  event Ev_17 severity activity high format "x"
  telemetry Chalpha: string
  telemetry ChBBAa2: string size 8
  sync command CMDBBAa
  sync command CMDtheta
  text event port logTextOut
  telemetry Chomi51: U8
  telemetry ChAaBB: string size 8
  telemetry Chxi37: F32
  telemetry Chpsi3: string
  telemetry Cheta: U8
  product container Conteps
  telemetry port tlmOut
  sync command CMDAaBB
  sync command CMDlam60
  telemetry Chz92: U8
  sync command CMDBBBB7
  command recv port cmdIn
  telemetry Chkappa91: U8
  sync command CMD_a
  sync command CMDf9
  sync command CMDtau
  sync command CMDAaBB10
  telemetry Chchi: I16
  event Eveps severity activity high format "x"
  sync product recv port dpRecv
  sync command CMDrho50
  telemetry Chsig21: U32
  telemetry Chomega: string size 8
  param Prmd: U32
  event port logOut
  command reg port cmdRegOut
  telemetry ChBB: F32
  telemetry Chpi: I16
  sync command CMDeps
  guarded input port ptheta32: [2] PortG
  sync command CMDiota
  product record Recf: I16
  sync command CMDZ
  telemetry Chgamma: I16
  param Prmomi34: U32
  sync command CMDdelta25
  event EvBBAa4 severity activity high format "x"
  sync command CMDbeta23
  sync command CMDx10
  param Prmx2: U32
  product request port dpReq
  param Prmx229: U32
  sync command CMDxi
  telemetry Chlam82: I16
  telemetry ChZ32: string size 8
  telemetry Chphi: I16
  telemetry ChBBBB: U32
  sync command CMDa
  sync command CMDtheta46
  telemetry Chf98: U8
  time get port timeGetOut
  telemetry ChAa: U32
  sync input port pdelta: PortG
  sync command CMDeta
  event Evkappa51 severity activity high format "x"
  telemetry ChAa82: I16
}
instance in_h25: Compe base id 0x22000 queue size 10
instance in_AaAa20: Compg63 base id 0x27000 queue size 10
instance in_gamma: Compe base id 0x29000 queue size 10
instance in_Aa: Compzeta base id 0xb000 queue size 10 stack size 1024 priority 4
instance in_zeta50: Compg63 base id 0x24000 queue size 10
instance in_AaBB: Compg63 base id 0x2c000 queue size 10
queued component Compg63 {
  event Ev_ severity activity high format "x"
  state machine instance smiAa: SMzeta
  product container Contgamma
  event Evbeta severity activity high format "x"
  event Evx11 severity activity high format "x"
  output port p_67: PortG
  event Evf severity activity high format "x"
  text event port logTextOut
  telemetry Chc: U8
  guarded input port pBBAa: PortG
  event Evx105 severity activity high format "x"
  event Evomega40 severity activity high format "x"
  telemetry port tlmOut
  event EvBB79 severity activity high format "x"
  state machine instance smirho64: SMzeta
  event Evups25 severity activity high format "x"
  event Evxi severity activity high format "x"
  async input port plam40: [5] PortG
  sync product recv port dpRecv
  event Eve severity activity high format "x"
  event Evsig14 severity activity high format "x"
  event EvAa70 severity activity high format "x"
  product container Contc29
  sync input port peps: [5] PortG
  param Prmalpha12: U32
  sync input port pd: [5] PortG
  event Evz severity activity high format "x"
  event Evchi severity activity high format "x"
  event Evx1081 severity activity high format "x"
  event Evpi37 severity activity high format "x"
  state machine instance sminu: SMzeta
  state machine instance smieta: SMzeta
  product container Contiota
  event Eveta40 severity activity high format "x"
  event Evg50 severity activity high format "x"
  product record Recg: string
  event EvBB severity activity high format "x"
  product request port dpReq
  event Ev_66 severity activity high format "x"
  event Ev_a75 severity activity high format "x"
  product get port dpGet
  event EvBBBB81 severity activity high format "x"
  telemetry Chx11: string
  sync input port p_a: PortG
  event Evmu56 severity activity high format "x"
  state machine instance smidelta: SMzeta
  event EvBBBB severity activity high format "x"
  param set port prmSetOut
  command recv port cmdIn
  telemetry Chpsi: F32
  event EvBBAa17 severity activity high format "x"
  telemetry Chd38: U32
  time get port timeGetOut
  command reg port cmdRegOut
  event Evmu severity activity high format "x"
  output port pBB23: [5] PortG
  product container Contomega
  event Evh severity activity high format "x"
  state machine instance smid: SMzeta
  command resp port cmdResponseOut
  param get port prmGetOut
  event EvBBAa severity activity high format "x"
  guarded input port pe: [9] PortG
  event Evkappa severity activity high format "x"
  param Prmpsi: U32
  event Evx1095 severity activity high format "x"
  product send port dpSend
  event Evc severity activity high format "x"
  state machine instance smipi1: SMzeta
  event Evx252 severity activity high format "x"
  telemetry Chx179: string size 8
  event port logOut
  product container Contphi
  output port pAaAa87: [9] PortG
  async input port px232: PortG
  state machine instance smiBBAa: SMzeta
  event Eviota severity activity high format "x"
  state machine instance smigamma99: SMzeta
}
topology Toppsi39 {
  instance in_eta
  import TopBBAa21
  instance in_g
  import Topb
  instance in_x218
  instance in_f28
  import Topb98
  instance in_eps4
  connections Gx10 {
    in_eps4.p_25 -> in_eta.pphi30
    in_g.px259 -> in_g.prho
    in_z76.p_67 -> in_a36.pAaAa54
    in_x218.pBB23 -> in_a36.psig
    in_sig.pe60 -> in_z76.pe
    in_z76.pAaAa87 -> in_g.pxi
    in_f28.palpha -> in_eta.peta
    in_eps4.ph -> in_x218.plam40
    in_f28.px1049 -> in_eps4.ptheta43
    in_g.ppi -> in_eps4.pAaAa54
    in_eta.pe60 -> in_eps4.pgamma77
    in_f28.psig10 -> in_eps4.palpha45
    in_x218.pAaAa87 -> in_a36.pomi
    in_eps4.pZ -> in_x218.pe
    in_eps4.pb30 -> in_z76.p_a
    in_z76.pBB23 -> in_eta.pphi81
    in_g.pAa -> in_eps4.pomi
    in_eps4.px259 -> in_z76.pBBAa
    in_eps4.pBBBB -> in_a36.pAaAa54
    in_x218.pBB23 -> in_eta.pphi81
    in_g.pBBBB -> in_eta.pphi30
    in_x218.pAaAa87 -> in_eta.pc81
  }
  instance in_sig
  instance in_z76
  import TopBBBB
  import Topphi81
  instance in_a36
}
instance in_mu: Compg63 base id 0x39000 queue size 10
topology Topb98 {
  instance in_psi63
  instance in_theta71
  instance in_x1045
  instance in_theta
  instance in_BB48
  instance in_d67
  instance in___
  instance in__a65
}
instance in_z: Compz base id 0x5000 queue size 10
instance in_iota88: Compe base id 0x36000 queue size 10
instance in_f28: Compz base id 0x46000 queue size 10
instance in_chi81: Compe base id 0x2000 queue size 10
instance in_sig66: Compz base id 0x13000 queue size 10
instance in_psi: Compzeta base id 0x19000 queue size 10 stack size 1024 priority 4
instance in___: Compe base id 0x45000 queue size 10
instance in_nu: Compzeta base id 0xe000 queue size 10 stack size 1024 priority 8
topology TopBBAa21 {
  instance in_pi79
  instance in_sig66
  instance in_eps
  instance in_theta36
  instance in_gamma
  instance in_omega10
  instance in_b25
  instance in_BBAa71
  instance in_delta
  instance in_gamma60
  instance in_alpha
  instance in__
  instance in_nu
  connections Gnu {
    in_rho.pg -> in__.pdelta83
  }
  instance in_zeta50
  instance in_Aa
  instance in_psi
  connections Grho80 {
    in_iota.p_67 -> in_Aa.palpha96
    in_b.pZ -> in_xi.pc81
    in_delta.p_67 -> in_g53.ptheta32
    in_z.px1049 -> in_b.pomi
    in_AaAa20.pBB23 -> in_AaAa.peps
    in_omega.ppsi53 -> in_delta72.px1
    in_BB.pe60 -> in_pi79.pBBAa
    in_h.pa29 -> in_BB.pc81
    in__a.pZ -> in_BB.pc81
    in__.pb30 -> in__.pxi
    in_delta72.psig10 -> in_nu.pgamma77
    in_Aa.ph -> in_xi.pphi30
    in_psi.px259 -> in_iota31.p_47
    in_kappa.pe60 -> in_omega10.p_
    in_omega10.palpha10 -> in_omega10.p_47
    in_b25.pomega -> in_b25.psig90
    in_BBAa71.pe60 -> in_alpha.pphi30
    in_omega10.pAaBB -> in_BBBB.pdelta
    in_h25.pe60 -> in_omi.p_47
    in_AaAa20.p_67 -> in_gamma60.ptheta32
    in_z.px1049 -> in_sig66.pbeta
    in_omega.px1049 -> in_theta36.pd
    in_nu.pomega -> in_alpha.pAaAa22
    in_b25.pBBBB -> in_rho71.pchi73
    in_gamma.pe60 -> in_pi79.pe
  }
  instance in_rho71
  instance in_AaAa20
  instance in_rho
  instance in_g53
  instance in_h25
  instance in_f
  instance in_BB
  instance in_kappa
  instance in_delta72
  instance in_AaAa
  instance in_omega
  instance in_xi
  instance in_BBBB
  instance in_iota31
  instance in_omi
  instance in_g24
  instance in_z
  instance in__a
  instance in_iota
  instance in_pi
  instance in_b
  instance in_mu2
  instance in_zeta9
  instance in_h
}
instance in_rho: Compzeta base id 0x10000 queue size 10 stack size 1024 priority 5
instance in_delta: Compg63 base id 0x12000 queue size 10
queued component Compe {
  param set port prmSetOut
  telemetry Chg85: string
  guarded input port pAaAa22: [2] PortG
  async command CMDkappa50
  param Prmpi: U32
  product get port dpGet
  param Prmx11: U32
  async input port pc81: [2] PortG
  param Prma: U32
  text event port logTextOut
  product request port dpReq
  command reg port cmdRegOut
  command recv port cmdIn
  state machine instance smizeta25: SMzeta
  product container Contrho
  sync input port p__: PortG
  telemetry port tlmOut
  param Prmgamma4: U32
  async command CMDrho31
  product send port dpSend
  async input port pups84: [2] PortG
  sync product recv port dpRecv
  event Eva77 severity activity high format "x"
  telemetry Chx120: I16
  param get port prmGetOut
  async command CMDups12
  async input port pphi81: [9] PortG
  time get port timeGetOut
  output port pe60: PortG
  param Prmiota3: U32
  async command CMDx1077
  guarded input port pphi30: [9] PortG
  param Prmf: U32
  param PrmAa99: U32
  product record Recsig: U32
  async command CMDa26
  event port logOut
  command resp port cmdResponseOut
  param Prmzeta: U32
  event EvBBAa57 severity activity high format "x"
  sync input port peta: [2] PortG
  param Prmmu: U32
}
constant ktheta = [ {  }, { BB = 1, eps = 2.5, AaBB = 3, zeta = 1, eta = 2.5, iota = 1, xi = 3, delta = 2.5, nu = 3, BBAa = 3, BBBB = 3, alpha = 1 } ]
instance in_f: Compg63 base id 0x1c000 queue size 10
instance in_delta72: Compz base id 0x11000 queue size 10
topology Topb {
  import TopBBAa21
  connections Gzeta {
    in_AaBB.pAaAa87 -> in_a.pbeta
    in_phi.palpha10 -> in_z6.ptheta32
    in_Z21.pAa -> in_phi51.pdelta
  }
  instance in_x1155
  instance in_AaBB
  instance in_a
  instance in_mu75
  instance in_z6
  connections Gchi {
    in_AaBB.pAaAa87 -> in_phi51.pdelta
    in_Z21.px259 -> in_mu75.p__
    in_x1155.pAaAa87 -> in_Z21.pups
    in_x1155.pBB23 -> in_a.p_
    in_Z21.px162 -> in_z6.pdelta
  }
  connections Gg55 {
    
  }
  instance in_phi51
  instance in_phi
  connections Ga63 {
    in_a.ppsi53 -> in_phi.pbeta
    in_x1155.pBB23 -> in_AaBB.plam40
    in_Z21.pomega -> in_Z21.pups
    in_phi.palpha -> in_z6.pdelta
  }
  connections Gh {
    in_a.ppsi53 -> in_AaBB.px232
    in_AaBB.pBB23 -> in_x1155.peps
  }
  instance in_Z21
  connections Gtau {
    in_AaBB.p_67 -> in_mu75.pups84
    in_Z21.pomega -> in_a.pphi68
    in_Z21.pxi14 -> in_z6.ptheta32
    in_a.palpha -> in_Z21.pAaAa54
    in_x1155.pBB23 -> in_mu75.pAaAa22
    in_a.psig10 -> in_sig14.pups84
    in_a.px1049 -> in_x1155.px232
    in_phi.palpha -> in_x1155.px232
    in_x1155.pBB23 -> in_phi51.pdelta
    in_phi.px1049 -> in_mu75.pphi30
    in_x1155.p_67 -> in_phi51.pdelta
    in_Z21.plam -> in_AaBB.p_a
    in_x1155.pAaAa87 -> in_phi51.pdelta
    in_phi.psig10 -> in_phi51.pdelta
    in_phi.ppsi53 -> in_AaBB.px232
    in_Z21.pxi14 -> in_sig14.pups84
  }
  connections Gz69 {
    in_a.psig10 -> in_a.p_
    in_AaBB.pBB23 -> in_a.pbeta
  }
  connections Gmu42 {
    
  }
  connections Gb {
    in_mu75.pe60 -> in_phi.p_47
    in_x1155.pAaAa87 -> in_phi51.pdelta
    in_phi.px1049 -> in_z6.ptheta32
    in_Z21.pBBBB -> in_AaBB.px232
    in_sig14.pe60 -> in_x1155.pe
    in_Z21.ppi -> in_mu75.p__
    in_Z21.pg -> in_AaBB.pd
    in_Z21.pAa -> in_sig14.pphi81
    in_x1155.pBB23 -> in_Z21.pxi
    in_a.palpha10 -> in_a.pphi15
    in_a.palpha10 -> in_mu75.pphi30
    in_a.psig10 -> in_Z21.pchi73
    in_phi.pAaBB -> in_AaBB.pd
  }
  instance in_sig14
  import Topphi81
}
instance in_gamma60: CompAaBB base id 0xf000
instance in_pi79: Compg63 base id 0x17000 queue size 10
constant kAaBB81 = 2.5
instance in_z6: CompAaBB base id 0x2e000
instance in__a65: Compz base id 0x42000 queue size 10
instance in_x1045: Compz base id 0x44000 queue size 10
instance in_sig14: Compe base id 0x2f000 queue size 10
topology TopBBBB {
  connections Gd {
    
  }
  import TopBBAa21
  connections Gdelta86 {
    in_beta12.pe60 -> in_phi62.px1065
    in_phi62.pxi14 -> in_mu.pBBAa
    in_BB29.p_67 -> in_BB29.peps
    in_ups95.pe60 -> in_BB29.pBBAa
    in_iota88.pe60 -> in_h19.pdelta
    in_BB29.pAaAa87 -> in_mu.peps
    in_phi62.pAa -> in_ups24.ptheta32
  }
  import Topb
  instance in_h19
  instance in_beta12
  instance in_mu
  instance in_sig0
  instance in_phi62
  connections Gx1 {
    in_phi62.pZ -> in_ups24.pdelta
    in_mu.pBB23 -> in_beta12.pups84
  }
  import Topphi81
  connections Glam {
    in_mu.pBB23 -> in_delta73.p__
    in_BB29.pBB23 -> in_phi62.pgamma77
  }
  connections Gpsi8 {
    in_phi62.ph -> in_delta73.pc81
  }
  instance in_ups95
  connections Galpha28 {
    
  }
  connections Gxi {
    in_delta73.pe60 -> in_delta73.pphi81
    in_BB29.pBB23 -> in_iota88.pphi30
  }
  connections G_19 {
    in_phi62.px162 -> in_iota88.pc81
    in_mu.pBB23 -> in_BB29.pe
    in_BB29.pAaAa87 -> in_phi62.pgamma77
    in_mu.p_67 -> in_mu.pBBAa
  }
  connections Gd35 {
    in_phi62.p_25 -> in_ups95.pAaAa22
  }
  instance in_iota88
  instance in_delta73
  instance in_ups24
  instance in_BB29
}
instance in_a: Compz base id 0x2b000 queue size 10
instance in_h54: Compg63 base id 0x1000 queue size 10
instance in_iota: Compg63 base id 0x4000 queue size 10
