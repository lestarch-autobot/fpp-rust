# valid: states, signals, actions, guards and choices with these names; used by a component
state machine M {
  action axAaAaAaAa
  action axAaAaAaBB
  action axAaAaBBAa
  action axAaAaBBBB
  action axAaBBAaAa
  action axAaBBAaBB
  action axAaBBBBAa
  action axAaBBBBBB
  action axBBAaAaAa
  guard gxAaAaAaAa
  guard gxAaAaAaBB
  guard gxAaAaBBAa
  guard gxAaAaBBBB
  guard gxAaBBAaAa
  guard gxAaBBAaBB
  guard gxAaBBBBAa
  guard gxAaBBBBBB
  guard gxBBAaAaAa
  signal sxAaAaAaAa
  signal sxAaAaAaBB
  signal sxAaAaBBAa
  signal sxAaAaBBBB
  signal sxAaBBAaAa
  signal sxAaBBAaBB
  signal sxAaBBBBAa
  signal sxAaBBBBBB
  signal sxBBAaAaAa
  initial do { axAaAaAaAa, axAaAaAaBB, axAaAaBBAa, axAaAaBBBB, axAaBBAaAa } enter txAaAaAaAa
  choice cxAaAaAaAa { if gxAaAaAaAa do { axAaAaAaAa } enter txAaAaAaBB else enter txAaAaAaAa }
  choice cxAaAaAaBB { if gxAaAaAaBB do { axAaAaAaBB } enter txAaAaBBAa else enter txAaAaAaAa }
  choice cxAaAaBBAa { if gxAaAaBBAa do { axAaAaBBAa } enter txAaAaBBBB else enter txAaAaAaAa }
  choice cxAaAaBBBB { if gxAaAaBBBB do { axAaAaBBBB } enter txAaBBAaAa else enter txAaAaAaAa }
  choice cxAaBBAaAa { if gxAaBBAaAa do { axAaBBAaAa } enter txAaBBAaBB else enter txAaAaAaAa }
  choice cxAaBBAaBB { if gxAaBBAaBB do { axAaBBAaBB } enter txAaBBBBAa else enter txAaAaAaAa }
  choice cxAaBBBBAa { if gxAaBBBBAa do { axAaBBBBAa } enter txAaBBBBBB else enter txAaAaAaAa }
  choice cxAaBBBBBB { if gxAaBBBBBB do { axAaBBBBBB } enter txBBAaAaAa else enter txAaAaAaAa }
  choice cxBBAaAaAa { if gxBBAaAaAa do { axBBAaAaAa } enter txAaAaAaAa else enter txAaAaAaAa }
  state txAaAaAaAa {
    entry do { axAaAaAaAa }
    on sxAaAaAaAa enter cxAaAaAaAa
    on sxAaAaAaBB if gxAaAaAaBB do { axAaAaAaBB, axAaAaAaAa } enter txAaAaAaBB
    on sxAaAaBBAa if gxAaAaBBAa do { axAaAaBBAa, axAaAaAaAa } enter txAaAaBBAa
    on sxAaAaBBBB if gxAaAaBBBB do { axAaAaBBBB, axAaAaAaAa } enter txAaAaBBBB
    on sxAaBBAaAa if gxAaBBAaAa do { axAaBBAaAa, axAaAaAaAa } enter txAaBBAaAa
    on sxAaBBAaBB if gxAaBBAaBB do { axAaBBAaBB, axAaAaAaAa } enter txAaBBAaBB
    on sxAaBBBBAa if gxAaBBBBAa do { axAaBBBBAa, axAaAaAaAa } enter txAaBBBBAa
    on sxAaBBBBBB if gxAaBBBBBB do { axAaBBBBBB, axAaAaAaAa } enter txAaBBBBBB
    on sxBBAaAaAa if gxBBAaAaAa do { axBBAaAaAa, axAaAaAaAa } enter txBBAaAaAa
  }
  state txAaAaAaBB {
    entry do { axAaAaAaBB }
    on sxAaAaAaAa enter cxAaAaAaBB
    on sxAaAaAaBB if gxAaAaAaBB do { axAaAaAaBB, axAaAaAaBB } enter txAaAaAaBB
    on sxAaAaBBAa if gxAaAaBBAa do { axAaAaBBAa, axAaAaAaBB } enter txAaAaBBAa
    on sxAaAaBBBB if gxAaAaBBBB do { axAaAaBBBB, axAaAaAaBB } enter txAaAaBBBB
    on sxAaBBAaAa if gxAaBBAaAa do { axAaBBAaAa, axAaAaAaBB } enter txAaBBAaAa
    on sxAaBBAaBB if gxAaBBAaBB do { axAaBBAaBB, axAaAaAaBB } enter txAaBBAaBB
    on sxAaBBBBAa if gxAaBBBBAa do { axAaBBBBAa, axAaAaAaBB } enter txAaBBBBAa
    on sxAaBBBBBB if gxAaBBBBBB do { axAaBBBBBB, axAaAaAaBB } enter txAaBBBBBB
    on sxBBAaAaAa if gxBBAaAaAa do { axBBAaAaAa, axAaAaAaBB } enter txBBAaAaAa
  }
  state txAaAaBBAa {
    entry do { axAaAaBBAa }
    on sxAaAaAaAa enter cxAaAaBBAa
    on sxAaAaAaBB if gxAaAaAaBB do { axAaAaAaBB, axAaAaBBAa } enter txAaAaAaBB
    on sxAaAaBBAa if gxAaAaBBAa do { axAaAaBBAa, axAaAaBBAa } enter txAaAaBBAa
    on sxAaAaBBBB if gxAaAaBBBB do { axAaAaBBBB, axAaAaBBAa } enter txAaAaBBBB
    on sxAaBBAaAa if gxAaBBAaAa do { axAaBBAaAa, axAaAaBBAa } enter txAaBBAaAa
    on sxAaBBAaBB if gxAaBBAaBB do { axAaBBAaBB, axAaAaBBAa } enter txAaBBAaBB
    on sxAaBBBBAa if gxAaBBBBAa do { axAaBBBBAa, axAaAaBBAa } enter txAaBBBBAa
    on sxAaBBBBBB if gxAaBBBBBB do { axAaBBBBBB, axAaAaBBAa } enter txAaBBBBBB
    on sxBBAaAaAa if gxBBAaAaAa do { axBBAaAaAa, axAaAaBBAa } enter txBBAaAaAa
  }
  state txAaAaBBBB {
    entry do { axAaAaBBBB }
    on sxAaAaAaAa enter cxAaAaBBBB
    on sxAaAaAaBB if gxAaAaAaBB do { axAaAaAaBB, axAaAaBBBB } enter txAaAaAaBB
    on sxAaAaBBAa if gxAaAaBBAa do { axAaAaBBAa, axAaAaBBBB } enter txAaAaBBAa
    on sxAaAaBBBB if gxAaAaBBBB do { axAaAaBBBB, axAaAaBBBB } enter txAaAaBBBB
    on sxAaBBAaAa if gxAaBBAaAa do { axAaBBAaAa, axAaAaBBBB } enter txAaBBAaAa
    on sxAaBBAaBB if gxAaBBAaBB do { axAaBBAaBB, axAaAaBBBB } enter txAaBBAaBB
    on sxAaBBBBAa if gxAaBBBBAa do { axAaBBBBAa, axAaAaBBBB } enter txAaBBBBAa
    on sxAaBBBBBB if gxAaBBBBBB do { axAaBBBBBB, axAaAaBBBB } enter txAaBBBBBB
    on sxBBAaAaAa if gxBBAaAaAa do { axBBAaAaAa, axAaAaBBBB } enter txBBAaAaAa
  }
  state txAaBBAaAa {
    entry do { axAaBBAaAa }
    on sxAaAaAaAa enter cxAaBBAaAa
    on sxAaAaAaBB if gxAaAaAaBB do { axAaAaAaBB, axAaBBAaAa } enter txAaAaAaBB
    on sxAaAaBBAa if gxAaAaBBAa do { axAaAaBBAa, axAaBBAaAa } enter txAaAaBBAa
    on sxAaAaBBBB if gxAaAaBBBB do { axAaAaBBBB, axAaBBAaAa } enter txAaAaBBBB
    on sxAaBBAaAa if gxAaBBAaAa do { axAaBBAaAa, axAaBBAaAa } enter txAaBBAaAa
    on sxAaBBAaBB if gxAaBBAaBB do { axAaBBAaBB, axAaBBAaAa } enter txAaBBAaBB
    on sxAaBBBBAa if gxAaBBBBAa do { axAaBBBBAa, axAaBBAaAa } enter txAaBBBBAa
    on sxAaBBBBBB if gxAaBBBBBB do { axAaBBBBBB, axAaBBAaAa } enter txAaBBBBBB
    on sxBBAaAaAa if gxBBAaAaAa do { axBBAaAaAa, axAaBBAaAa } enter txBBAaAaAa
  }
  state txAaBBAaBB {
    entry do { axAaBBAaBB }
    on sxAaAaAaAa enter cxAaBBAaBB
    on sxAaAaAaBB if gxAaAaAaBB do { axAaAaAaBB, axAaBBAaBB } enter txAaAaAaBB
    on sxAaAaBBAa if gxAaAaBBAa do { axAaAaBBAa, axAaBBAaBB } enter txAaAaBBAa
    on sxAaAaBBBB if gxAaAaBBBB do { axAaAaBBBB, axAaBBAaBB } enter txAaAaBBBB
    on sxAaBBAaAa if gxAaBBAaAa do { axAaBBAaAa, axAaBBAaBB } enter txAaBBAaAa
    on sxAaBBAaBB if gxAaBBAaBB do { axAaBBAaBB, axAaBBAaBB } enter txAaBBAaBB
    on sxAaBBBBAa if gxAaBBBBAa do { axAaBBBBAa, axAaBBAaBB } enter txAaBBBBAa
    on sxAaBBBBBB if gxAaBBBBBB do { axAaBBBBBB, axAaBBAaBB } enter txAaBBBBBB
    on sxBBAaAaAa if gxBBAaAaAa do { axBBAaAaAa, axAaBBAaBB } enter txBBAaAaAa
  }
  state txAaBBBBAa {
    entry do { axAaBBBBAa }
    on sxAaAaAaAa enter cxAaBBBBAa
    on sxAaAaAaBB if gxAaAaAaBB do { axAaAaAaBB, axAaBBBBAa } enter txAaAaAaBB
    on sxAaAaBBAa if gxAaAaBBAa do { axAaAaBBAa, axAaBBBBAa } enter txAaAaBBAa
    on sxAaAaBBBB if gxAaAaBBBB do { axAaAaBBBB, axAaBBBBAa } enter txAaAaBBBB
    on sxAaBBAaAa if gxAaBBAaAa do { axAaBBAaAa, axAaBBBBAa } enter txAaBBAaAa
    on sxAaBBAaBB if gxAaBBAaBB do { axAaBBAaBB, axAaBBBBAa } enter txAaBBAaBB
    on sxAaBBBBAa if gxAaBBBBAa do { axAaBBBBAa, axAaBBBBAa } enter txAaBBBBAa
    on sxAaBBBBBB if gxAaBBBBBB do { axAaBBBBBB, axAaBBBBAa } enter txAaBBBBBB
    on sxBBAaAaAa if gxBBAaAaAa do { axBBAaAaAa, axAaBBBBAa } enter txBBAaAaAa
  }
  state txAaBBBBBB {
    entry do { axAaBBBBBB }
    on sxAaAaAaAa enter cxAaBBBBBB
    on sxAaAaAaBB if gxAaAaAaBB do { axAaAaAaBB, axAaBBBBBB } enter txAaAaAaBB
    on sxAaAaBBAa if gxAaAaBBAa do { axAaAaBBAa, axAaBBBBBB } enter txAaAaBBAa
    on sxAaAaBBBB if gxAaAaBBBB do { axAaAaBBBB, axAaBBBBBB } enter txAaAaBBBB
    on sxAaBBAaAa if gxAaBBAaAa do { axAaBBAaAa, axAaBBBBBB } enter txAaBBAaAa
    on sxAaBBAaBB if gxAaBBAaBB do { axAaBBAaBB, axAaBBBBBB } enter txAaBBAaBB
    on sxAaBBBBAa if gxAaBBBBAa do { axAaBBBBAa, axAaBBBBBB } enter txAaBBBBAa
    on sxAaBBBBBB if gxAaBBBBBB do { axAaBBBBBB, axAaBBBBBB } enter txAaBBBBBB
    on sxBBAaAaAa if gxBBAaAaAa do { axBBAaAaAa, axAaBBBBBB } enter txBBAaAaAa
  }
  state txBBAaAaAa {
    entry do { axBBAaAaAa }
    on sxAaAaAaAa enter cxBBAaAaAa
    on sxAaAaAaBB if gxAaAaAaBB do { axAaAaAaBB, axBBAaAaAa } enter txAaAaAaBB
    on sxAaAaBBAa if gxAaAaBBAa do { axAaAaBBAa, axBBAaAaAa } enter txAaAaBBAa
    on sxAaAaBBBB if gxAaAaBBBB do { axAaAaBBBB, axBBAaAaAa } enter txAaAaBBBB
    on sxAaBBAaAa if gxAaBBAaAa do { axAaBBAaAa, axBBAaAaAa } enter txAaBBAaAa
    on sxAaBBAaBB if gxAaBBAaBB do { axAaBBAaBB, axBBAaAaAa } enter txAaBBAaBB
    on sxAaBBBBAa if gxAaBBBBAa do { axAaBBBBAa, axBBAaAaAa } enter txAaBBBBAa
    on sxAaBBBBBB if gxAaBBBBBB do { axAaBBBBBB, axBBAaAaAa } enter txAaBBBBBB
    on sxBBAaAaAa if gxBBAaAaAa do { axBBAaAaAa, axBBAaAaAa } enter txBBAaAaAa
  }
}
active component C {
  state machine instance mxAaAaAaAa: M
  state machine instance mxAaAaAaBB: M
  state machine instance mxAaAaBBAa: M
  state machine instance mxAaAaBBBB: M
  state machine instance mxAaBBAaAa: M
  state machine instance mxAaBBAaBB: M
}
instance c: C base id 0x100 queue size 10 stack size 100 priority 1
