state machine M {
  guard g
  signal s
  state Init { on s enter Init }
  initial enter Init
  state Sz { on s enter Jn }
  state Skilo { on s enter Jmm }
  state SBB { on s enter Srr }
  state SCc { on s enter Srr }
  state SBBBB { on s enter Skilo }
  choice JBravo { if g enter JBravo else enter Sq }
  choice JBBAa { if g enter Jmm else enter Srr }
  choice Jc { if g enter Jmm else enter Sq }
  choice Jrr { if g enter Srr else enter Sz }
  choice JBBBB { if g enter JBBAa else enter SBBBB }
  state Srr { on s enter SoO }
  choice JXx { if g enter Jn else enter Sz }
  state Sq { on s enter Jc }
  choice Jn { if g enter JXx else enter SoO }
  state SXx { on s enter SoO }
  choice Jkilo { if g enter JBravo else enter Srr }
  state SoO { on s enter Srr }
  choice Jmm { if g enter JBBAa else enter Sz }
}
