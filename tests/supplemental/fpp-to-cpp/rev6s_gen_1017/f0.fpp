queued component Comptheta82 {
  output port pe: [9] PortG
  match ppi with plam
  output port pAaBB8: [9] PortG
  product container Conttau1 id 0
  output port plam31: PortG
  sync input port p__60: [5] PortG
  telemetry Chbeta: I16
  output port pg: [5] PortG
  output port pAaAa14: PortG
  sync input port pmu: [9] PortG
  product container Contmu85 id 7
  command resp port cmdResponseOut
  async input port peta: [9] PortG
  state machine instance smi_a27: SMeps
  product record Rectau: Teps9
  output port px1: [2] PortG
  product container Contf35
  match ph33 with pgamma70
  event port logOut
  output port pbeta55: [2] PortG
  product container Contphi
  event Eveta79 severity activity high format "x"
  event Ev_ severity activity high format "x"
  sync input port px2: PortG
  event Evmu32 severity activity high id 2 format "x"
  output port ppi: [9] PortG
  sync input port pBBAa: [9] PortG
  output port ptheta: [2] PortG
  text event port logTextOut
  sync input port pc59: PortG
  sync input port plam36: [2] PortG
  command reg port cmdRegOut
  param set port prmSetOut
  output port px10: [2] PortG
  telemetry Chomega90: Tb34
  time get port timeGetOut
  telemetry Chrho93: string size 8
  telemetry Chxi: F32
  telemetry ChAa: Teps9
  guarded input port palpha76: [5] PortG
  param get port prmGetOut
  event Evtau75 severity activity high format "x"
  sync input port pdelta48: [9] PortG
  sync input port pgamma70: PortG
  telemetry Chpi: string size 8
  output port ppsi48: [5] PortG
  product get port dpGet
  command recv port cmdIn
  state machine instance smiZ9: SMBB
  output port pa76: [2] PortG
  sync input port pomega: [2] PortG
  event Eviota severity activity high id 0 format "x"
  state machine instance smiomega62: SMeps
  guarded input port p_97: PortG
  product send port dpSend
  telemetry Chomega: Teps9
  state machine instance smiAaBB40: SMx107
  output port pb83: [5] PortG
  guarded input port plam: [9] PortG
  telemetry port tlmOut
  output port ptheta58: [2] PortG
  output port px102: [5] PortG
  product container ContBBAa id 16
  output port prho6: PortG
  output port ph33: PortG
  match plam31 with p_97
  telemetry Ch_16: I16
  output port pBBBB36: PortG
  output port p_a39: [5] PortG
  output port ppsi: [5] PortG
  telemetry Cheta: U8
  product request port dpReq
  sync product recv port dpRecv
  state machine instance smichi18: SMx1115
}
constant kAaBB17 = 2.5
instance in_alpha64: Comptheta82 base id 0x5000 queue size 10
state machine SMx107 {
  signal seta
  signal skappa86
  signal schi99
  signal sb: string
  signal sz69
  signal siota36
  action ag
  action amu13
  action ah97
  action amu
  action aomega
  guard gomi
  guard gbeta75
  guard ge35
  guard gtau
  guard gz
  initial do { ag, aomega } enter Srho92
  choice Clam23 { if ge35 do { amu } enter Srho92.Somi19 else enter Csig76 }
  choice Calpha91 { if gomi do { amu13 } enter Spi16 else enter Cpsi68 }
  choice Cnu { if gbeta75 enter Spi16 else do { ah97, amu } enter Sd81.CBB92 }
  choice Cx10 { if gz enter Srho92 else do { ah97 } enter Srho92.Somi19.Csig }
  choice Clam48 { if gtau enter Srho92 else enter Ctau }
  choice Csig76 { if gtau do { aomega, amu } enter Sd81 else do { ah97 } enter Ce23 }
  choice Cz10 { if gtau do { ag, aomega, aomega } enter Srho92 else enter Sd81.C__1 }
  choice Cpsi68 { if gbeta75 enter Sd81 else do { amu13, ah97 } enter Cgamma88 }
  choice Cg { if ge35 enter Srho92 else do { aomega } enter Calpha91 }
  choice Ce23 { if gz enter Spi16 else enter Cz }
  choice Cz { if gtau do { ag, amu, aomega } enter Srho92 else do { ah97, ag, amu13 } enter Cz10 }
  choice Clam49 { if gbeta75 enter Srho92.Somi19 else do { ag, amu13, amu } enter Spi16.Cb37 }
  choice Cnu47 { if gz enter Spi16 else enter Sd81 }
  state Srho92 {
    initial enter C__0
    choice Czeta16 { if gomi do { amu13, amu, ah97 } enter Srho92 else do { amu, aomega } enter Cnu }
    choice C__0 { if gz enter Spi16 else enter Srho92.Cups46 }
    state Somi19 {
      initial do { ag, aomega, ah97 } enter Cd
      choice Cd { if gomi do { ag } enter Spi16 else enter Sd81.Cxi }
      choice Csig { if gtau do { ag, ag } enter Srho92 else do { aomega, amu13, aomega } enter Cg }
      choice Ce27 { if gbeta75 do { amu13, ag, aomega } enter Srho92 else enter Clam23 }
      on seta enter Spi16
      exit do { ah97 }
    }
    choice C_85 { if gomi enter Sd81 else enter Srho92.Czeta16 }
    choice Cups46 { if gbeta75 enter Srho92 else enter Ckappa }
    on seta enter Srho92.Somi19
    on skappa86 enter Sd81.Cdelta7
    on siota36 do { aomega }
  }
  state Spi16 {
    initial enter Cb37
    choice Cb37 { if gomi do { amu13, amu, amu } enter Srho92 else do { aomega, ah97 } enter Ceps }
    on seta enter Sd81
    on sb if gz do { ah97, ah97 } enter Spi16
    exit do { amu }
  }
  choice Ceps { if gbeta75 do { amu13, aomega } enter Srho92.Somi19 else enter Srho92.Somi19.Ce27 }
  choice Ctheta56 { if gtau enter Srho92 else enter Cx10 }
  choice Cxi3 { if gomi do { aomega, ah97 } enter Srho92 else do { amu13, ah97 } enter Clam49 }
  choice Cxi54 { if ge35 do { amu13 } enter Srho92 else do { amu13 } enter Clam48 }
  choice Cgamma88 { if gbeta75 do { aomega, ag } enter Srho92 else enter Cnu47 }
  choice Ckappa { if ge35 enter Srho92.Somi19 else enter Srho92.C_85 }
  choice Ctau { if ge35 do { amu, aomega } enter Srho92 else do { aomega, ag, amu } enter Srho92.C__0 }
  state Sd81 {
    initial enter Cpi
    choice Cpi { if gbeta75 do { ah97, amu, ag } enter Spi16 else enter Srho92.Somi19.Cd }
    choice CBB92 { if gtau do { amu, amu13 } enter Sd81 else enter Cxi3 }
    choice Cxi { if ge35 do { aomega, amu13, aomega } enter Srho92.Somi19 else do { amu13 } enter Cxi54 }
    choice C__1 { if ge35 do { amu, ah97 } enter Srho92 else do { ah97, aomega, ah97 } enter Ctheta56 }
    choice Cdelta7 { if gomi do { aomega } enter Sd81 else do { ag, aomega, ah97 } enter Sd81.Cpi }
    on siota36 enter Sd81
  }
}
state machine SMe10 {
  signal sx227
  signal smu: bool
  action azeta
  action aiota72
  action ac8
  action adelta
  action arho
  action aAa
  action af
  action aBB89
  action ag3
  guard gchi
  initial enter S_a
  choice Czeta82 { if gchi enter Se else enter SBBBB2.Ciota47 }
  choice Cups { if gchi enter Skappa.Slam87 else do { azeta } enter Comi }
  state Seta21 {
    initial do { azeta, af } enter S_a.Sx259
    choice Cpi81 { if gchi do { adelta, ac8 } enter Sphi78 else enter Cxi83 }
    on sx227 enter Se
    exit do { azeta }
  }
  state SBBBB2 {
    initial enter Ciota47
    state Ssig18 {
      initial enter Cg50
      choice Cg50 { if gchi enter Spi36 else do { azeta, aAa, aiota72 } enter Cgamma32 }
      on sx227 enter Sz
      entry do { adelta }
      exit do { arho }
    }
    choice Ciota47 { if gchi enter Skappa.Slam87.SAa96 else enter Ceps56 }
    on sx227 enter Spi36
  }
  choice Cxi83 { if gchi do { ac8 } enter SBBBB2 else do { aBB89, af, adelta } enter S_a.Ce }
  choice CAaBB { if gchi enter Se else enter Cups }
  state SBBAa45 {
  }
  choice CBBAa { if gchi enter Sphi78 else enter CAa }
  state Somega92 {
    on sx227 enter Sgamma
  }
  choice CBB { if gchi do { azeta } enter Somega92 else do { af, af } enter Sgamma.Cf68 }
  choice Ch { if gchi do { af, aBB89 } enter Spi36 else do { ag3, arho, adelta } enter Ckappa69 }
  choice CAa { if gchi do { ag3, af } enter Spi36 else do { adelta } enter Cxi39 }
  state Sgamma {
    initial enter Cf68
    choice Cf68 { if gchi do { aiota72, arho } enter Somega92 else do { arho, aAa, adelta } enter CZ19 }
    on sx227 enter SBBBB2.Ssig18
    exit do { aBB89 }
  }
  choice Comi { if gchi enter SBBAa45 else do { af, aBB89, af } enter S_a.Sx259.Cbeta89 }
  choice Cchi85 { if gchi enter Somega92 else enter Cf }
  state Skappa {
    initial do { arho } enter Slam87
    state Slam87 {
      initial enter Cf6
      choice Cf6 { if gchi do { arho, azeta } enter Skappa.Slam87.SAa96 else enter Se.C_65 }
      state SAa96 {
        initial enter Sphi78
        choice Cx11 { if gchi do { ag3, aiota72 } enter Skappa else do { aAa, aBB89, aAa } enter CBB }
        on sx227 enter Sz70
      }
      choice Cdelta { if gchi enter Sz else enter Ceps77 }
      on sx227 enter Seta21
      exit do { af }
    }
    on sx227 enter Skappa.Slam87
    entry do { aBB89 }
  }
  state Sz70 {
    on sx227 enter Sphi78
    on sx227 enter Skappa.Slam87.SAa96
    on smu do { adelta } enter Skappa
    on sx227 if gchi do { aBB89 }
  }
  choice Ceps56 { if gchi enter Somega92 else do { aAa, azeta, ag3 } enter S_a.S_15.Cx2 }
  state Se {
    initial do { aBB89, aiota72, af } enter Comega
    choice C_65 { if gchi do { ac8, aBB89 } enter Se else enter Ctheta }
    choice Comega { if gchi do { aBB89, arho } enter Sgamma else do { ag3, af, af } enter CBBAa }
    on sx227 enter SBBBB2
    entry do { aiota72 }
  }
  choice Ckappa69 { if gchi enter Sgamma else do { ag3, arho } enter CAaBB }
  state Sz {
    on sx227 enter Skappa.Slam87.SAa96
    exit do { af }
  }
  choice Cgamma32 { if gchi do { ac8, ag3 } enter Sgamma else do { ac8, ac8 } enter Ca }
  state Spi36 {
    on sx227 enter Somega92
    entry do { arho }
    exit do { aiota72 }
  }
  choice CZ19 { if gchi enter Sphi78 else enter Cchi85 }
  choice Ceps77 { if gchi enter Skappa.Slam87 else enter Se.Comega }
  choice Ciota { if gchi enter Spi36 else enter Skappa.Slam87.SAa96 }
  state S_a {
    choice Ce { if gchi do { ag3 } enter SBBBB2 else enter Ciota }
    state Sx259 {
      initial enter Spi36
      choice Cbeta89 { if gchi do { af, azeta, ac8 } enter Seta21 else enter Skappa.Slam87.Cf6 }
      on sx227 enter S_a.S_15
      entry do { azeta }
    }
    state S_15 {
      initial do { adelta } enter Sphi78
      choice Cx2 { if gchi do { aiota72 } enter Sgamma else enter SBBBB2.Ssig18.Cg50 }
      on sx227 enter Skappa
      entry do { azeta }
    }
    on sx227 enter S_a.Sx259
    on smu enter Czeta82
  }
  state Sphi78 {
    on sx227 enter SBBAa45
  }
  choice Ca { if gchi do { af, aiota72 } enter Seta21 else do { af } enter Ch }
  choice Cf { if gchi enter Sphi78 else do { aAa, aAa, af } enter Skappa.Slam87.Cdelta }
  choice Cxi39 { if gchi enter S_a.S_15 else do { aBB89, ac8 } enter Cb }
  choice Cb { if gchi do { aBB89, ac8, adelta } enter Sz70 else do { aAa } enter Seta21.Cpi81 }
  choice Ctheta { if gchi enter Sphi78 else enter Skappa.Slam87.SAa96.Cx11 }
}
instance in_phi: Comptheta82 base id 0x2000 queue size 10
constant kx11 = [ true ]
instance in_xi: Comptheta82 base id 0x1000 queue size 10
enum Tb34 { Kb, Keta60, Ktau, Kh60, KAaBB5, K__44, Kphi, K__, Komi, Kchi81 }
