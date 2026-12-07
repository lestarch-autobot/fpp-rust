# valid: states, signals, actions, guards and choices with these names; used by a component
state machine M {
  action axAaAaAa
  action aq4_long_name_for_ordering
  action aq6_long_name_for_ordering
  action aq7_long_name_for_ordering
  action aq3_long_name_for_ordering
  action axBBAaAa
  action axBBAaBB
  action aq5_long_name_for_ordering
  action axBBBBAa
  action axBBBBBB
  action aq2_long_name_for_ordering
  action aq0_long_name_for_ordering
  action aq1_long_name_for_ordering
  action aq8_long_name_for_ordering
  action axAaAaBB
  action axAaBBBB
  action axAaBBAa
  guard gxAaAaAa
  guard gq4_long_name_for_ordering
  guard gq6_long_name_for_ordering
  guard gq7_long_name_for_ordering
  guard gq3_long_name_for_ordering
  guard gxBBAaAa
  guard gxBBAaBB
  guard gq5_long_name_for_ordering
  guard gxBBBBAa
  guard gxBBBBBB
  guard gq2_long_name_for_ordering
  guard gq0_long_name_for_ordering
  guard gq1_long_name_for_ordering
  guard gq8_long_name_for_ordering
  guard gxAaAaBB
  guard gxAaBBBB
  guard gxAaBBAa
  signal sxAaAaAa
  signal sq4_long_name_for_ordering
  signal sq6_long_name_for_ordering
  signal sq7_long_name_for_ordering
  signal sq3_long_name_for_ordering
  signal sxBBAaAa
  signal sxBBAaBB
  signal sq5_long_name_for_ordering
  signal sxBBBBAa
  signal sxBBBBBB
  signal sq2_long_name_for_ordering
  signal sq0_long_name_for_ordering
  signal sq1_long_name_for_ordering
  signal sq8_long_name_for_ordering
  signal sxAaAaBB
  signal sxAaBBBB
  signal sxAaBBAa
  initial do { axAaAaAa, aq4_long_name_for_ordering, aq6_long_name_for_ordering, aq7_long_name_for_ordering, aq3_long_name_for_ordering } enter txAaAaAa
  choice cxAaAaAa { if gxAaAaAa do { axAaAaAa } enter tq4_long_name_for_ordering else enter txAaAaAa }
  choice cq4_long_name_for_ordering { if gq4_long_name_for_ordering do { aq4_long_name_for_ordering } enter tq6_long_name_for_ordering else enter txAaAaAa }
  choice cq6_long_name_for_ordering { if gq6_long_name_for_ordering do { aq6_long_name_for_ordering } enter tq7_long_name_for_ordering else enter txAaAaAa }
  choice cq7_long_name_for_ordering { if gq7_long_name_for_ordering do { aq7_long_name_for_ordering } enter tq3_long_name_for_ordering else enter txAaAaAa }
  choice cq3_long_name_for_ordering { if gq3_long_name_for_ordering do { aq3_long_name_for_ordering } enter txBBAaAa else enter txAaAaAa }
  choice cxBBAaAa { if gxBBAaAa do { axBBAaAa } enter txBBAaBB else enter txAaAaAa }
  choice cxBBAaBB { if gxBBAaBB do { axBBAaBB } enter tq5_long_name_for_ordering else enter txAaAaAa }
  choice cq5_long_name_for_ordering { if gq5_long_name_for_ordering do { aq5_long_name_for_ordering } enter txBBBBAa else enter txAaAaAa }
  choice cxBBBBAa { if gxBBBBAa do { axBBBBAa } enter txBBBBBB else enter txAaAaAa }
  choice cxBBBBBB { if gxBBBBBB do { axBBBBBB } enter tq2_long_name_for_ordering else enter txAaAaAa }
  choice cq2_long_name_for_ordering { if gq2_long_name_for_ordering do { aq2_long_name_for_ordering } enter tq0_long_name_for_ordering else enter txAaAaAa }
  choice cq0_long_name_for_ordering { if gq0_long_name_for_ordering do { aq0_long_name_for_ordering } enter tq1_long_name_for_ordering else enter txAaAaAa }
  choice cq1_long_name_for_ordering { if gq1_long_name_for_ordering do { aq1_long_name_for_ordering } enter tq8_long_name_for_ordering else enter txAaAaAa }
  choice cq8_long_name_for_ordering { if gq8_long_name_for_ordering do { aq8_long_name_for_ordering } enter txAaAaBB else enter txAaAaAa }
  choice cxAaAaBB { if gxAaAaBB do { axAaAaBB } enter txAaBBBB else enter txAaAaAa }
  choice cxAaBBBB { if gxAaBBBB do { axAaBBBB } enter txAaBBAa else enter txAaAaAa }
  choice cxAaBBAa { if gxAaBBAa do { axAaBBAa } enter txAaAaAa else enter txAaAaAa }
  state txAaAaAa {
    entry do { axAaAaAa }
    on sxAaAaAa enter cxAaAaAa
    on sq4_long_name_for_ordering if gq4_long_name_for_ordering do { aq4_long_name_for_ordering, axAaAaAa } enter tq4_long_name_for_ordering
    on sq6_long_name_for_ordering if gq6_long_name_for_ordering do { aq6_long_name_for_ordering, axAaAaAa } enter tq6_long_name_for_ordering
    on sq7_long_name_for_ordering if gq7_long_name_for_ordering do { aq7_long_name_for_ordering, axAaAaAa } enter tq7_long_name_for_ordering
    on sq3_long_name_for_ordering if gq3_long_name_for_ordering do { aq3_long_name_for_ordering, axAaAaAa } enter tq3_long_name_for_ordering
    on sxBBAaAa if gxBBAaAa do { axBBAaAa, axAaAaAa } enter txBBAaAa
    on sxBBAaBB if gxBBAaBB do { axBBAaBB, axAaAaAa } enter txBBAaBB
    on sq5_long_name_for_ordering if gq5_long_name_for_ordering do { aq5_long_name_for_ordering, axAaAaAa } enter tq5_long_name_for_ordering
    on sxBBBBAa if gxBBBBAa do { axBBBBAa, axAaAaAa } enter txBBBBAa
    on sxBBBBBB if gxBBBBBB do { axBBBBBB, axAaAaAa } enter txBBBBBB
    on sq2_long_name_for_ordering if gq2_long_name_for_ordering do { aq2_long_name_for_ordering, axAaAaAa } enter tq2_long_name_for_ordering
    on sq0_long_name_for_ordering if gq0_long_name_for_ordering do { aq0_long_name_for_ordering, axAaAaAa } enter tq0_long_name_for_ordering
    on sq1_long_name_for_ordering if gq1_long_name_for_ordering do { aq1_long_name_for_ordering, axAaAaAa } enter tq1_long_name_for_ordering
    on sq8_long_name_for_ordering if gq8_long_name_for_ordering do { aq8_long_name_for_ordering, axAaAaAa } enter tq8_long_name_for_ordering
    on sxAaAaBB if gxAaAaBB do { axAaAaBB, axAaAaAa } enter txAaAaBB
    on sxAaBBBB if gxAaBBBB do { axAaBBBB, axAaAaAa } enter txAaBBBB
    on sxAaBBAa if gxAaBBAa do { axAaBBAa, axAaAaAa } enter txAaBBAa
  }
  state tq4_long_name_for_ordering {
    entry do { aq4_long_name_for_ordering }
    on sxAaAaAa enter cq4_long_name_for_ordering
    on sq4_long_name_for_ordering if gq4_long_name_for_ordering do { aq4_long_name_for_ordering, aq4_long_name_for_ordering } enter tq4_long_name_for_ordering
    on sq6_long_name_for_ordering if gq6_long_name_for_ordering do { aq6_long_name_for_ordering, aq4_long_name_for_ordering } enter tq6_long_name_for_ordering
    on sq7_long_name_for_ordering if gq7_long_name_for_ordering do { aq7_long_name_for_ordering, aq4_long_name_for_ordering } enter tq7_long_name_for_ordering
    on sq3_long_name_for_ordering if gq3_long_name_for_ordering do { aq3_long_name_for_ordering, aq4_long_name_for_ordering } enter tq3_long_name_for_ordering
    on sxBBAaAa if gxBBAaAa do { axBBAaAa, aq4_long_name_for_ordering } enter txBBAaAa
    on sxBBAaBB if gxBBAaBB do { axBBAaBB, aq4_long_name_for_ordering } enter txBBAaBB
    on sq5_long_name_for_ordering if gq5_long_name_for_ordering do { aq5_long_name_for_ordering, aq4_long_name_for_ordering } enter tq5_long_name_for_ordering
    on sxBBBBAa if gxBBBBAa do { axBBBBAa, aq4_long_name_for_ordering } enter txBBBBAa
    on sxBBBBBB if gxBBBBBB do { axBBBBBB, aq4_long_name_for_ordering } enter txBBBBBB
    on sq2_long_name_for_ordering if gq2_long_name_for_ordering do { aq2_long_name_for_ordering, aq4_long_name_for_ordering } enter tq2_long_name_for_ordering
    on sq0_long_name_for_ordering if gq0_long_name_for_ordering do { aq0_long_name_for_ordering, aq4_long_name_for_ordering } enter tq0_long_name_for_ordering
    on sq1_long_name_for_ordering if gq1_long_name_for_ordering do { aq1_long_name_for_ordering, aq4_long_name_for_ordering } enter tq1_long_name_for_ordering
    on sq8_long_name_for_ordering if gq8_long_name_for_ordering do { aq8_long_name_for_ordering, aq4_long_name_for_ordering } enter tq8_long_name_for_ordering
    on sxAaAaBB if gxAaAaBB do { axAaAaBB, aq4_long_name_for_ordering } enter txAaAaBB
    on sxAaBBBB if gxAaBBBB do { axAaBBBB, aq4_long_name_for_ordering } enter txAaBBBB
    on sxAaBBAa if gxAaBBAa do { axAaBBAa, aq4_long_name_for_ordering } enter txAaBBAa
  }
  state tq6_long_name_for_ordering {
    entry do { aq6_long_name_for_ordering }
    on sxAaAaAa enter cq6_long_name_for_ordering
    on sq4_long_name_for_ordering if gq4_long_name_for_ordering do { aq4_long_name_for_ordering, aq6_long_name_for_ordering } enter tq4_long_name_for_ordering
    on sq6_long_name_for_ordering if gq6_long_name_for_ordering do { aq6_long_name_for_ordering, aq6_long_name_for_ordering } enter tq6_long_name_for_ordering
    on sq7_long_name_for_ordering if gq7_long_name_for_ordering do { aq7_long_name_for_ordering, aq6_long_name_for_ordering } enter tq7_long_name_for_ordering
    on sq3_long_name_for_ordering if gq3_long_name_for_ordering do { aq3_long_name_for_ordering, aq6_long_name_for_ordering } enter tq3_long_name_for_ordering
    on sxBBAaAa if gxBBAaAa do { axBBAaAa, aq6_long_name_for_ordering } enter txBBAaAa
    on sxBBAaBB if gxBBAaBB do { axBBAaBB, aq6_long_name_for_ordering } enter txBBAaBB
    on sq5_long_name_for_ordering if gq5_long_name_for_ordering do { aq5_long_name_for_ordering, aq6_long_name_for_ordering } enter tq5_long_name_for_ordering
    on sxBBBBAa if gxBBBBAa do { axBBBBAa, aq6_long_name_for_ordering } enter txBBBBAa
    on sxBBBBBB if gxBBBBBB do { axBBBBBB, aq6_long_name_for_ordering } enter txBBBBBB
    on sq2_long_name_for_ordering if gq2_long_name_for_ordering do { aq2_long_name_for_ordering, aq6_long_name_for_ordering } enter tq2_long_name_for_ordering
    on sq0_long_name_for_ordering if gq0_long_name_for_ordering do { aq0_long_name_for_ordering, aq6_long_name_for_ordering } enter tq0_long_name_for_ordering
    on sq1_long_name_for_ordering if gq1_long_name_for_ordering do { aq1_long_name_for_ordering, aq6_long_name_for_ordering } enter tq1_long_name_for_ordering
    on sq8_long_name_for_ordering if gq8_long_name_for_ordering do { aq8_long_name_for_ordering, aq6_long_name_for_ordering } enter tq8_long_name_for_ordering
    on sxAaAaBB if gxAaAaBB do { axAaAaBB, aq6_long_name_for_ordering } enter txAaAaBB
    on sxAaBBBB if gxAaBBBB do { axAaBBBB, aq6_long_name_for_ordering } enter txAaBBBB
    on sxAaBBAa if gxAaBBAa do { axAaBBAa, aq6_long_name_for_ordering } enter txAaBBAa
  }
  state tq7_long_name_for_ordering {
    entry do { aq7_long_name_for_ordering }
    on sxAaAaAa enter cq7_long_name_for_ordering
    on sq4_long_name_for_ordering if gq4_long_name_for_ordering do { aq4_long_name_for_ordering, aq7_long_name_for_ordering } enter tq4_long_name_for_ordering
    on sq6_long_name_for_ordering if gq6_long_name_for_ordering do { aq6_long_name_for_ordering, aq7_long_name_for_ordering } enter tq6_long_name_for_ordering
    on sq7_long_name_for_ordering if gq7_long_name_for_ordering do { aq7_long_name_for_ordering, aq7_long_name_for_ordering } enter tq7_long_name_for_ordering
    on sq3_long_name_for_ordering if gq3_long_name_for_ordering do { aq3_long_name_for_ordering, aq7_long_name_for_ordering } enter tq3_long_name_for_ordering
    on sxBBAaAa if gxBBAaAa do { axBBAaAa, aq7_long_name_for_ordering } enter txBBAaAa
    on sxBBAaBB if gxBBAaBB do { axBBAaBB, aq7_long_name_for_ordering } enter txBBAaBB
    on sq5_long_name_for_ordering if gq5_long_name_for_ordering do { aq5_long_name_for_ordering, aq7_long_name_for_ordering } enter tq5_long_name_for_ordering
    on sxBBBBAa if gxBBBBAa do { axBBBBAa, aq7_long_name_for_ordering } enter txBBBBAa
    on sxBBBBBB if gxBBBBBB do { axBBBBBB, aq7_long_name_for_ordering } enter txBBBBBB
    on sq2_long_name_for_ordering if gq2_long_name_for_ordering do { aq2_long_name_for_ordering, aq7_long_name_for_ordering } enter tq2_long_name_for_ordering
    on sq0_long_name_for_ordering if gq0_long_name_for_ordering do { aq0_long_name_for_ordering, aq7_long_name_for_ordering } enter tq0_long_name_for_ordering
    on sq1_long_name_for_ordering if gq1_long_name_for_ordering do { aq1_long_name_for_ordering, aq7_long_name_for_ordering } enter tq1_long_name_for_ordering
    on sq8_long_name_for_ordering if gq8_long_name_for_ordering do { aq8_long_name_for_ordering, aq7_long_name_for_ordering } enter tq8_long_name_for_ordering
    on sxAaAaBB if gxAaAaBB do { axAaAaBB, aq7_long_name_for_ordering } enter txAaAaBB
    on sxAaBBBB if gxAaBBBB do { axAaBBBB, aq7_long_name_for_ordering } enter txAaBBBB
    on sxAaBBAa if gxAaBBAa do { axAaBBAa, aq7_long_name_for_ordering } enter txAaBBAa
  }
  state tq3_long_name_for_ordering {
    entry do { aq3_long_name_for_ordering }
    on sxAaAaAa enter cq3_long_name_for_ordering
    on sq4_long_name_for_ordering if gq4_long_name_for_ordering do { aq4_long_name_for_ordering, aq3_long_name_for_ordering } enter tq4_long_name_for_ordering
    on sq6_long_name_for_ordering if gq6_long_name_for_ordering do { aq6_long_name_for_ordering, aq3_long_name_for_ordering } enter tq6_long_name_for_ordering
    on sq7_long_name_for_ordering if gq7_long_name_for_ordering do { aq7_long_name_for_ordering, aq3_long_name_for_ordering } enter tq7_long_name_for_ordering
    on sq3_long_name_for_ordering if gq3_long_name_for_ordering do { aq3_long_name_for_ordering, aq3_long_name_for_ordering } enter tq3_long_name_for_ordering
    on sxBBAaAa if gxBBAaAa do { axBBAaAa, aq3_long_name_for_ordering } enter txBBAaAa
    on sxBBAaBB if gxBBAaBB do { axBBAaBB, aq3_long_name_for_ordering } enter txBBAaBB
    on sq5_long_name_for_ordering if gq5_long_name_for_ordering do { aq5_long_name_for_ordering, aq3_long_name_for_ordering } enter tq5_long_name_for_ordering
    on sxBBBBAa if gxBBBBAa do { axBBBBAa, aq3_long_name_for_ordering } enter txBBBBAa
    on sxBBBBBB if gxBBBBBB do { axBBBBBB, aq3_long_name_for_ordering } enter txBBBBBB
    on sq2_long_name_for_ordering if gq2_long_name_for_ordering do { aq2_long_name_for_ordering, aq3_long_name_for_ordering } enter tq2_long_name_for_ordering
    on sq0_long_name_for_ordering if gq0_long_name_for_ordering do { aq0_long_name_for_ordering, aq3_long_name_for_ordering } enter tq0_long_name_for_ordering
    on sq1_long_name_for_ordering if gq1_long_name_for_ordering do { aq1_long_name_for_ordering, aq3_long_name_for_ordering } enter tq1_long_name_for_ordering
    on sq8_long_name_for_ordering if gq8_long_name_for_ordering do { aq8_long_name_for_ordering, aq3_long_name_for_ordering } enter tq8_long_name_for_ordering
    on sxAaAaBB if gxAaAaBB do { axAaAaBB, aq3_long_name_for_ordering } enter txAaAaBB
    on sxAaBBBB if gxAaBBBB do { axAaBBBB, aq3_long_name_for_ordering } enter txAaBBBB
    on sxAaBBAa if gxAaBBAa do { axAaBBAa, aq3_long_name_for_ordering } enter txAaBBAa
  }
  state txBBAaAa {
    entry do { axBBAaAa }
    on sxAaAaAa enter cxBBAaAa
    on sq4_long_name_for_ordering if gq4_long_name_for_ordering do { aq4_long_name_for_ordering, axBBAaAa } enter tq4_long_name_for_ordering
    on sq6_long_name_for_ordering if gq6_long_name_for_ordering do { aq6_long_name_for_ordering, axBBAaAa } enter tq6_long_name_for_ordering
    on sq7_long_name_for_ordering if gq7_long_name_for_ordering do { aq7_long_name_for_ordering, axBBAaAa } enter tq7_long_name_for_ordering
    on sq3_long_name_for_ordering if gq3_long_name_for_ordering do { aq3_long_name_for_ordering, axBBAaAa } enter tq3_long_name_for_ordering
    on sxBBAaAa if gxBBAaAa do { axBBAaAa, axBBAaAa } enter txBBAaAa
    on sxBBAaBB if gxBBAaBB do { axBBAaBB, axBBAaAa } enter txBBAaBB
    on sq5_long_name_for_ordering if gq5_long_name_for_ordering do { aq5_long_name_for_ordering, axBBAaAa } enter tq5_long_name_for_ordering
    on sxBBBBAa if gxBBBBAa do { axBBBBAa, axBBAaAa } enter txBBBBAa
    on sxBBBBBB if gxBBBBBB do { axBBBBBB, axBBAaAa } enter txBBBBBB
    on sq2_long_name_for_ordering if gq2_long_name_for_ordering do { aq2_long_name_for_ordering, axBBAaAa } enter tq2_long_name_for_ordering
    on sq0_long_name_for_ordering if gq0_long_name_for_ordering do { aq0_long_name_for_ordering, axBBAaAa } enter tq0_long_name_for_ordering
    on sq1_long_name_for_ordering if gq1_long_name_for_ordering do { aq1_long_name_for_ordering, axBBAaAa } enter tq1_long_name_for_ordering
    on sq8_long_name_for_ordering if gq8_long_name_for_ordering do { aq8_long_name_for_ordering, axBBAaAa } enter tq8_long_name_for_ordering
    on sxAaAaBB if gxAaAaBB do { axAaAaBB, axBBAaAa } enter txAaAaBB
    on sxAaBBBB if gxAaBBBB do { axAaBBBB, axBBAaAa } enter txAaBBBB
    on sxAaBBAa if gxAaBBAa do { axAaBBAa, axBBAaAa } enter txAaBBAa
  }
  state txBBAaBB {
    entry do { axBBAaBB }
    on sxAaAaAa enter cxBBAaBB
    on sq4_long_name_for_ordering if gq4_long_name_for_ordering do { aq4_long_name_for_ordering, axBBAaBB } enter tq4_long_name_for_ordering
    on sq6_long_name_for_ordering if gq6_long_name_for_ordering do { aq6_long_name_for_ordering, axBBAaBB } enter tq6_long_name_for_ordering
    on sq7_long_name_for_ordering if gq7_long_name_for_ordering do { aq7_long_name_for_ordering, axBBAaBB } enter tq7_long_name_for_ordering
    on sq3_long_name_for_ordering if gq3_long_name_for_ordering do { aq3_long_name_for_ordering, axBBAaBB } enter tq3_long_name_for_ordering
    on sxBBAaAa if gxBBAaAa do { axBBAaAa, axBBAaBB } enter txBBAaAa
    on sxBBAaBB if gxBBAaBB do { axBBAaBB, axBBAaBB } enter txBBAaBB
    on sq5_long_name_for_ordering if gq5_long_name_for_ordering do { aq5_long_name_for_ordering, axBBAaBB } enter tq5_long_name_for_ordering
    on sxBBBBAa if gxBBBBAa do { axBBBBAa, axBBAaBB } enter txBBBBAa
    on sxBBBBBB if gxBBBBBB do { axBBBBBB, axBBAaBB } enter txBBBBBB
    on sq2_long_name_for_ordering if gq2_long_name_for_ordering do { aq2_long_name_for_ordering, axBBAaBB } enter tq2_long_name_for_ordering
    on sq0_long_name_for_ordering if gq0_long_name_for_ordering do { aq0_long_name_for_ordering, axBBAaBB } enter tq0_long_name_for_ordering
    on sq1_long_name_for_ordering if gq1_long_name_for_ordering do { aq1_long_name_for_ordering, axBBAaBB } enter tq1_long_name_for_ordering
    on sq8_long_name_for_ordering if gq8_long_name_for_ordering do { aq8_long_name_for_ordering, axBBAaBB } enter tq8_long_name_for_ordering
    on sxAaAaBB if gxAaAaBB do { axAaAaBB, axBBAaBB } enter txAaAaBB
    on sxAaBBBB if gxAaBBBB do { axAaBBBB, axBBAaBB } enter txAaBBBB
    on sxAaBBAa if gxAaBBAa do { axAaBBAa, axBBAaBB } enter txAaBBAa
  }
  state tq5_long_name_for_ordering {
    entry do { aq5_long_name_for_ordering }
    on sxAaAaAa enter cq5_long_name_for_ordering
    on sq4_long_name_for_ordering if gq4_long_name_for_ordering do { aq4_long_name_for_ordering, aq5_long_name_for_ordering } enter tq4_long_name_for_ordering
    on sq6_long_name_for_ordering if gq6_long_name_for_ordering do { aq6_long_name_for_ordering, aq5_long_name_for_ordering } enter tq6_long_name_for_ordering
    on sq7_long_name_for_ordering if gq7_long_name_for_ordering do { aq7_long_name_for_ordering, aq5_long_name_for_ordering } enter tq7_long_name_for_ordering
    on sq3_long_name_for_ordering if gq3_long_name_for_ordering do { aq3_long_name_for_ordering, aq5_long_name_for_ordering } enter tq3_long_name_for_ordering
    on sxBBAaAa if gxBBAaAa do { axBBAaAa, aq5_long_name_for_ordering } enter txBBAaAa
    on sxBBAaBB if gxBBAaBB do { axBBAaBB, aq5_long_name_for_ordering } enter txBBAaBB
    on sq5_long_name_for_ordering if gq5_long_name_for_ordering do { aq5_long_name_for_ordering, aq5_long_name_for_ordering } enter tq5_long_name_for_ordering
    on sxBBBBAa if gxBBBBAa do { axBBBBAa, aq5_long_name_for_ordering } enter txBBBBAa
    on sxBBBBBB if gxBBBBBB do { axBBBBBB, aq5_long_name_for_ordering } enter txBBBBBB
    on sq2_long_name_for_ordering if gq2_long_name_for_ordering do { aq2_long_name_for_ordering, aq5_long_name_for_ordering } enter tq2_long_name_for_ordering
    on sq0_long_name_for_ordering if gq0_long_name_for_ordering do { aq0_long_name_for_ordering, aq5_long_name_for_ordering } enter tq0_long_name_for_ordering
    on sq1_long_name_for_ordering if gq1_long_name_for_ordering do { aq1_long_name_for_ordering, aq5_long_name_for_ordering } enter tq1_long_name_for_ordering
    on sq8_long_name_for_ordering if gq8_long_name_for_ordering do { aq8_long_name_for_ordering, aq5_long_name_for_ordering } enter tq8_long_name_for_ordering
    on sxAaAaBB if gxAaAaBB do { axAaAaBB, aq5_long_name_for_ordering } enter txAaAaBB
    on sxAaBBBB if gxAaBBBB do { axAaBBBB, aq5_long_name_for_ordering } enter txAaBBBB
    on sxAaBBAa if gxAaBBAa do { axAaBBAa, aq5_long_name_for_ordering } enter txAaBBAa
  }
  state txBBBBAa {
    entry do { axBBBBAa }
    on sxAaAaAa enter cxBBBBAa
    on sq4_long_name_for_ordering if gq4_long_name_for_ordering do { aq4_long_name_for_ordering, axBBBBAa } enter tq4_long_name_for_ordering
    on sq6_long_name_for_ordering if gq6_long_name_for_ordering do { aq6_long_name_for_ordering, axBBBBAa } enter tq6_long_name_for_ordering
    on sq7_long_name_for_ordering if gq7_long_name_for_ordering do { aq7_long_name_for_ordering, axBBBBAa } enter tq7_long_name_for_ordering
    on sq3_long_name_for_ordering if gq3_long_name_for_ordering do { aq3_long_name_for_ordering, axBBBBAa } enter tq3_long_name_for_ordering
    on sxBBAaAa if gxBBAaAa do { axBBAaAa, axBBBBAa } enter txBBAaAa
    on sxBBAaBB if gxBBAaBB do { axBBAaBB, axBBBBAa } enter txBBAaBB
    on sq5_long_name_for_ordering if gq5_long_name_for_ordering do { aq5_long_name_for_ordering, axBBBBAa } enter tq5_long_name_for_ordering
    on sxBBBBAa if gxBBBBAa do { axBBBBAa, axBBBBAa } enter txBBBBAa
    on sxBBBBBB if gxBBBBBB do { axBBBBBB, axBBBBAa } enter txBBBBBB
    on sq2_long_name_for_ordering if gq2_long_name_for_ordering do { aq2_long_name_for_ordering, axBBBBAa } enter tq2_long_name_for_ordering
    on sq0_long_name_for_ordering if gq0_long_name_for_ordering do { aq0_long_name_for_ordering, axBBBBAa } enter tq0_long_name_for_ordering
    on sq1_long_name_for_ordering if gq1_long_name_for_ordering do { aq1_long_name_for_ordering, axBBBBAa } enter tq1_long_name_for_ordering
    on sq8_long_name_for_ordering if gq8_long_name_for_ordering do { aq8_long_name_for_ordering, axBBBBAa } enter tq8_long_name_for_ordering
    on sxAaAaBB if gxAaAaBB do { axAaAaBB, axBBBBAa } enter txAaAaBB
    on sxAaBBBB if gxAaBBBB do { axAaBBBB, axBBBBAa } enter txAaBBBB
    on sxAaBBAa if gxAaBBAa do { axAaBBAa, axBBBBAa } enter txAaBBAa
  }
  state txBBBBBB {
    entry do { axBBBBBB }
    on sxAaAaAa enter cxBBBBBB
    on sq4_long_name_for_ordering if gq4_long_name_for_ordering do { aq4_long_name_for_ordering, axBBBBBB } enter tq4_long_name_for_ordering
    on sq6_long_name_for_ordering if gq6_long_name_for_ordering do { aq6_long_name_for_ordering, axBBBBBB } enter tq6_long_name_for_ordering
    on sq7_long_name_for_ordering if gq7_long_name_for_ordering do { aq7_long_name_for_ordering, axBBBBBB } enter tq7_long_name_for_ordering
    on sq3_long_name_for_ordering if gq3_long_name_for_ordering do { aq3_long_name_for_ordering, axBBBBBB } enter tq3_long_name_for_ordering
    on sxBBAaAa if gxBBAaAa do { axBBAaAa, axBBBBBB } enter txBBAaAa
    on sxBBAaBB if gxBBAaBB do { axBBAaBB, axBBBBBB } enter txBBAaBB
    on sq5_long_name_for_ordering if gq5_long_name_for_ordering do { aq5_long_name_for_ordering, axBBBBBB } enter tq5_long_name_for_ordering
    on sxBBBBAa if gxBBBBAa do { axBBBBAa, axBBBBBB } enter txBBBBAa
    on sxBBBBBB if gxBBBBBB do { axBBBBBB, axBBBBBB } enter txBBBBBB
    on sq2_long_name_for_ordering if gq2_long_name_for_ordering do { aq2_long_name_for_ordering, axBBBBBB } enter tq2_long_name_for_ordering
    on sq0_long_name_for_ordering if gq0_long_name_for_ordering do { aq0_long_name_for_ordering, axBBBBBB } enter tq0_long_name_for_ordering
    on sq1_long_name_for_ordering if gq1_long_name_for_ordering do { aq1_long_name_for_ordering, axBBBBBB } enter tq1_long_name_for_ordering
    on sq8_long_name_for_ordering if gq8_long_name_for_ordering do { aq8_long_name_for_ordering, axBBBBBB } enter tq8_long_name_for_ordering
    on sxAaAaBB if gxAaAaBB do { axAaAaBB, axBBBBBB } enter txAaAaBB
    on sxAaBBBB if gxAaBBBB do { axAaBBBB, axBBBBBB } enter txAaBBBB
    on sxAaBBAa if gxAaBBAa do { axAaBBAa, axBBBBBB } enter txAaBBAa
  }
  state tq2_long_name_for_ordering {
    entry do { aq2_long_name_for_ordering }
    on sxAaAaAa enter cq2_long_name_for_ordering
    on sq4_long_name_for_ordering if gq4_long_name_for_ordering do { aq4_long_name_for_ordering, aq2_long_name_for_ordering } enter tq4_long_name_for_ordering
    on sq6_long_name_for_ordering if gq6_long_name_for_ordering do { aq6_long_name_for_ordering, aq2_long_name_for_ordering } enter tq6_long_name_for_ordering
    on sq7_long_name_for_ordering if gq7_long_name_for_ordering do { aq7_long_name_for_ordering, aq2_long_name_for_ordering } enter tq7_long_name_for_ordering
    on sq3_long_name_for_ordering if gq3_long_name_for_ordering do { aq3_long_name_for_ordering, aq2_long_name_for_ordering } enter tq3_long_name_for_ordering
    on sxBBAaAa if gxBBAaAa do { axBBAaAa, aq2_long_name_for_ordering } enter txBBAaAa
    on sxBBAaBB if gxBBAaBB do { axBBAaBB, aq2_long_name_for_ordering } enter txBBAaBB
    on sq5_long_name_for_ordering if gq5_long_name_for_ordering do { aq5_long_name_for_ordering, aq2_long_name_for_ordering } enter tq5_long_name_for_ordering
    on sxBBBBAa if gxBBBBAa do { axBBBBAa, aq2_long_name_for_ordering } enter txBBBBAa
    on sxBBBBBB if gxBBBBBB do { axBBBBBB, aq2_long_name_for_ordering } enter txBBBBBB
    on sq2_long_name_for_ordering if gq2_long_name_for_ordering do { aq2_long_name_for_ordering, aq2_long_name_for_ordering } enter tq2_long_name_for_ordering
    on sq0_long_name_for_ordering if gq0_long_name_for_ordering do { aq0_long_name_for_ordering, aq2_long_name_for_ordering } enter tq0_long_name_for_ordering
    on sq1_long_name_for_ordering if gq1_long_name_for_ordering do { aq1_long_name_for_ordering, aq2_long_name_for_ordering } enter tq1_long_name_for_ordering
    on sq8_long_name_for_ordering if gq8_long_name_for_ordering do { aq8_long_name_for_ordering, aq2_long_name_for_ordering } enter tq8_long_name_for_ordering
    on sxAaAaBB if gxAaAaBB do { axAaAaBB, aq2_long_name_for_ordering } enter txAaAaBB
    on sxAaBBBB if gxAaBBBB do { axAaBBBB, aq2_long_name_for_ordering } enter txAaBBBB
    on sxAaBBAa if gxAaBBAa do { axAaBBAa, aq2_long_name_for_ordering } enter txAaBBAa
  }
  state tq0_long_name_for_ordering {
    entry do { aq0_long_name_for_ordering }
    on sxAaAaAa enter cq0_long_name_for_ordering
    on sq4_long_name_for_ordering if gq4_long_name_for_ordering do { aq4_long_name_for_ordering, aq0_long_name_for_ordering } enter tq4_long_name_for_ordering
    on sq6_long_name_for_ordering if gq6_long_name_for_ordering do { aq6_long_name_for_ordering, aq0_long_name_for_ordering } enter tq6_long_name_for_ordering
    on sq7_long_name_for_ordering if gq7_long_name_for_ordering do { aq7_long_name_for_ordering, aq0_long_name_for_ordering } enter tq7_long_name_for_ordering
    on sq3_long_name_for_ordering if gq3_long_name_for_ordering do { aq3_long_name_for_ordering, aq0_long_name_for_ordering } enter tq3_long_name_for_ordering
    on sxBBAaAa if gxBBAaAa do { axBBAaAa, aq0_long_name_for_ordering } enter txBBAaAa
    on sxBBAaBB if gxBBAaBB do { axBBAaBB, aq0_long_name_for_ordering } enter txBBAaBB
    on sq5_long_name_for_ordering if gq5_long_name_for_ordering do { aq5_long_name_for_ordering, aq0_long_name_for_ordering } enter tq5_long_name_for_ordering
    on sxBBBBAa if gxBBBBAa do { axBBBBAa, aq0_long_name_for_ordering } enter txBBBBAa
    on sxBBBBBB if gxBBBBBB do { axBBBBBB, aq0_long_name_for_ordering } enter txBBBBBB
    on sq2_long_name_for_ordering if gq2_long_name_for_ordering do { aq2_long_name_for_ordering, aq0_long_name_for_ordering } enter tq2_long_name_for_ordering
    on sq0_long_name_for_ordering if gq0_long_name_for_ordering do { aq0_long_name_for_ordering, aq0_long_name_for_ordering } enter tq0_long_name_for_ordering
    on sq1_long_name_for_ordering if gq1_long_name_for_ordering do { aq1_long_name_for_ordering, aq0_long_name_for_ordering } enter tq1_long_name_for_ordering
    on sq8_long_name_for_ordering if gq8_long_name_for_ordering do { aq8_long_name_for_ordering, aq0_long_name_for_ordering } enter tq8_long_name_for_ordering
    on sxAaAaBB if gxAaAaBB do { axAaAaBB, aq0_long_name_for_ordering } enter txAaAaBB
    on sxAaBBBB if gxAaBBBB do { axAaBBBB, aq0_long_name_for_ordering } enter txAaBBBB
    on sxAaBBAa if gxAaBBAa do { axAaBBAa, aq0_long_name_for_ordering } enter txAaBBAa
  }
  state tq1_long_name_for_ordering {
    entry do { aq1_long_name_for_ordering }
    on sxAaAaAa enter cq1_long_name_for_ordering
    on sq4_long_name_for_ordering if gq4_long_name_for_ordering do { aq4_long_name_for_ordering, aq1_long_name_for_ordering } enter tq4_long_name_for_ordering
    on sq6_long_name_for_ordering if gq6_long_name_for_ordering do { aq6_long_name_for_ordering, aq1_long_name_for_ordering } enter tq6_long_name_for_ordering
    on sq7_long_name_for_ordering if gq7_long_name_for_ordering do { aq7_long_name_for_ordering, aq1_long_name_for_ordering } enter tq7_long_name_for_ordering
    on sq3_long_name_for_ordering if gq3_long_name_for_ordering do { aq3_long_name_for_ordering, aq1_long_name_for_ordering } enter tq3_long_name_for_ordering
    on sxBBAaAa if gxBBAaAa do { axBBAaAa, aq1_long_name_for_ordering } enter txBBAaAa
    on sxBBAaBB if gxBBAaBB do { axBBAaBB, aq1_long_name_for_ordering } enter txBBAaBB
    on sq5_long_name_for_ordering if gq5_long_name_for_ordering do { aq5_long_name_for_ordering, aq1_long_name_for_ordering } enter tq5_long_name_for_ordering
    on sxBBBBAa if gxBBBBAa do { axBBBBAa, aq1_long_name_for_ordering } enter txBBBBAa
    on sxBBBBBB if gxBBBBBB do { axBBBBBB, aq1_long_name_for_ordering } enter txBBBBBB
    on sq2_long_name_for_ordering if gq2_long_name_for_ordering do { aq2_long_name_for_ordering, aq1_long_name_for_ordering } enter tq2_long_name_for_ordering
    on sq0_long_name_for_ordering if gq0_long_name_for_ordering do { aq0_long_name_for_ordering, aq1_long_name_for_ordering } enter tq0_long_name_for_ordering
    on sq1_long_name_for_ordering if gq1_long_name_for_ordering do { aq1_long_name_for_ordering, aq1_long_name_for_ordering } enter tq1_long_name_for_ordering
    on sq8_long_name_for_ordering if gq8_long_name_for_ordering do { aq8_long_name_for_ordering, aq1_long_name_for_ordering } enter tq8_long_name_for_ordering
    on sxAaAaBB if gxAaAaBB do { axAaAaBB, aq1_long_name_for_ordering } enter txAaAaBB
    on sxAaBBBB if gxAaBBBB do { axAaBBBB, aq1_long_name_for_ordering } enter txAaBBBB
    on sxAaBBAa if gxAaBBAa do { axAaBBAa, aq1_long_name_for_ordering } enter txAaBBAa
  }
  state tq8_long_name_for_ordering {
    entry do { aq8_long_name_for_ordering }
    on sxAaAaAa enter cq8_long_name_for_ordering
    on sq4_long_name_for_ordering if gq4_long_name_for_ordering do { aq4_long_name_for_ordering, aq8_long_name_for_ordering } enter tq4_long_name_for_ordering
    on sq6_long_name_for_ordering if gq6_long_name_for_ordering do { aq6_long_name_for_ordering, aq8_long_name_for_ordering } enter tq6_long_name_for_ordering
    on sq7_long_name_for_ordering if gq7_long_name_for_ordering do { aq7_long_name_for_ordering, aq8_long_name_for_ordering } enter tq7_long_name_for_ordering
    on sq3_long_name_for_ordering if gq3_long_name_for_ordering do { aq3_long_name_for_ordering, aq8_long_name_for_ordering } enter tq3_long_name_for_ordering
    on sxBBAaAa if gxBBAaAa do { axBBAaAa, aq8_long_name_for_ordering } enter txBBAaAa
    on sxBBAaBB if gxBBAaBB do { axBBAaBB, aq8_long_name_for_ordering } enter txBBAaBB
    on sq5_long_name_for_ordering if gq5_long_name_for_ordering do { aq5_long_name_for_ordering, aq8_long_name_for_ordering } enter tq5_long_name_for_ordering
    on sxBBBBAa if gxBBBBAa do { axBBBBAa, aq8_long_name_for_ordering } enter txBBBBAa
    on sxBBBBBB if gxBBBBBB do { axBBBBBB, aq8_long_name_for_ordering } enter txBBBBBB
    on sq2_long_name_for_ordering if gq2_long_name_for_ordering do { aq2_long_name_for_ordering, aq8_long_name_for_ordering } enter tq2_long_name_for_ordering
    on sq0_long_name_for_ordering if gq0_long_name_for_ordering do { aq0_long_name_for_ordering, aq8_long_name_for_ordering } enter tq0_long_name_for_ordering
    on sq1_long_name_for_ordering if gq1_long_name_for_ordering do { aq1_long_name_for_ordering, aq8_long_name_for_ordering } enter tq1_long_name_for_ordering
    on sq8_long_name_for_ordering if gq8_long_name_for_ordering do { aq8_long_name_for_ordering, aq8_long_name_for_ordering } enter tq8_long_name_for_ordering
    on sxAaAaBB if gxAaAaBB do { axAaAaBB, aq8_long_name_for_ordering } enter txAaAaBB
    on sxAaBBBB if gxAaBBBB do { axAaBBBB, aq8_long_name_for_ordering } enter txAaBBBB
    on sxAaBBAa if gxAaBBAa do { axAaBBAa, aq8_long_name_for_ordering } enter txAaBBAa
  }
  state txAaAaBB {
    entry do { axAaAaBB }
    on sxAaAaAa enter cxAaAaBB
    on sq4_long_name_for_ordering if gq4_long_name_for_ordering do { aq4_long_name_for_ordering, axAaAaBB } enter tq4_long_name_for_ordering
    on sq6_long_name_for_ordering if gq6_long_name_for_ordering do { aq6_long_name_for_ordering, axAaAaBB } enter tq6_long_name_for_ordering
    on sq7_long_name_for_ordering if gq7_long_name_for_ordering do { aq7_long_name_for_ordering, axAaAaBB } enter tq7_long_name_for_ordering
    on sq3_long_name_for_ordering if gq3_long_name_for_ordering do { aq3_long_name_for_ordering, axAaAaBB } enter tq3_long_name_for_ordering
    on sxBBAaAa if gxBBAaAa do { axBBAaAa, axAaAaBB } enter txBBAaAa
    on sxBBAaBB if gxBBAaBB do { axBBAaBB, axAaAaBB } enter txBBAaBB
    on sq5_long_name_for_ordering if gq5_long_name_for_ordering do { aq5_long_name_for_ordering, axAaAaBB } enter tq5_long_name_for_ordering
    on sxBBBBAa if gxBBBBAa do { axBBBBAa, axAaAaBB } enter txBBBBAa
    on sxBBBBBB if gxBBBBBB do { axBBBBBB, axAaAaBB } enter txBBBBBB
    on sq2_long_name_for_ordering if gq2_long_name_for_ordering do { aq2_long_name_for_ordering, axAaAaBB } enter tq2_long_name_for_ordering
    on sq0_long_name_for_ordering if gq0_long_name_for_ordering do { aq0_long_name_for_ordering, axAaAaBB } enter tq0_long_name_for_ordering
    on sq1_long_name_for_ordering if gq1_long_name_for_ordering do { aq1_long_name_for_ordering, axAaAaBB } enter tq1_long_name_for_ordering
    on sq8_long_name_for_ordering if gq8_long_name_for_ordering do { aq8_long_name_for_ordering, axAaAaBB } enter tq8_long_name_for_ordering
    on sxAaAaBB if gxAaAaBB do { axAaAaBB, axAaAaBB } enter txAaAaBB
    on sxAaBBBB if gxAaBBBB do { axAaBBBB, axAaAaBB } enter txAaBBBB
    on sxAaBBAa if gxAaBBAa do { axAaBBAa, axAaAaBB } enter txAaBBAa
  }
  state txAaBBBB {
    entry do { axAaBBBB }
    on sxAaAaAa enter cxAaBBBB
    on sq4_long_name_for_ordering if gq4_long_name_for_ordering do { aq4_long_name_for_ordering, axAaBBBB } enter tq4_long_name_for_ordering
    on sq6_long_name_for_ordering if gq6_long_name_for_ordering do { aq6_long_name_for_ordering, axAaBBBB } enter tq6_long_name_for_ordering
    on sq7_long_name_for_ordering if gq7_long_name_for_ordering do { aq7_long_name_for_ordering, axAaBBBB } enter tq7_long_name_for_ordering
    on sq3_long_name_for_ordering if gq3_long_name_for_ordering do { aq3_long_name_for_ordering, axAaBBBB } enter tq3_long_name_for_ordering
    on sxBBAaAa if gxBBAaAa do { axBBAaAa, axAaBBBB } enter txBBAaAa
    on sxBBAaBB if gxBBAaBB do { axBBAaBB, axAaBBBB } enter txBBAaBB
    on sq5_long_name_for_ordering if gq5_long_name_for_ordering do { aq5_long_name_for_ordering, axAaBBBB } enter tq5_long_name_for_ordering
    on sxBBBBAa if gxBBBBAa do { axBBBBAa, axAaBBBB } enter txBBBBAa
    on sxBBBBBB if gxBBBBBB do { axBBBBBB, axAaBBBB } enter txBBBBBB
    on sq2_long_name_for_ordering if gq2_long_name_for_ordering do { aq2_long_name_for_ordering, axAaBBBB } enter tq2_long_name_for_ordering
    on sq0_long_name_for_ordering if gq0_long_name_for_ordering do { aq0_long_name_for_ordering, axAaBBBB } enter tq0_long_name_for_ordering
    on sq1_long_name_for_ordering if gq1_long_name_for_ordering do { aq1_long_name_for_ordering, axAaBBBB } enter tq1_long_name_for_ordering
    on sq8_long_name_for_ordering if gq8_long_name_for_ordering do { aq8_long_name_for_ordering, axAaBBBB } enter tq8_long_name_for_ordering
    on sxAaAaBB if gxAaAaBB do { axAaAaBB, axAaBBBB } enter txAaAaBB
    on sxAaBBBB if gxAaBBBB do { axAaBBBB, axAaBBBB } enter txAaBBBB
    on sxAaBBAa if gxAaBBAa do { axAaBBAa, axAaBBBB } enter txAaBBAa
  }
  state txAaBBAa {
    entry do { axAaBBAa }
    on sxAaAaAa enter cxAaBBAa
    on sq4_long_name_for_ordering if gq4_long_name_for_ordering do { aq4_long_name_for_ordering, axAaBBAa } enter tq4_long_name_for_ordering
    on sq6_long_name_for_ordering if gq6_long_name_for_ordering do { aq6_long_name_for_ordering, axAaBBAa } enter tq6_long_name_for_ordering
    on sq7_long_name_for_ordering if gq7_long_name_for_ordering do { aq7_long_name_for_ordering, axAaBBAa } enter tq7_long_name_for_ordering
    on sq3_long_name_for_ordering if gq3_long_name_for_ordering do { aq3_long_name_for_ordering, axAaBBAa } enter tq3_long_name_for_ordering
    on sxBBAaAa if gxBBAaAa do { axBBAaAa, axAaBBAa } enter txBBAaAa
    on sxBBAaBB if gxBBAaBB do { axBBAaBB, axAaBBAa } enter txBBAaBB
    on sq5_long_name_for_ordering if gq5_long_name_for_ordering do { aq5_long_name_for_ordering, axAaBBAa } enter tq5_long_name_for_ordering
    on sxBBBBAa if gxBBBBAa do { axBBBBAa, axAaBBAa } enter txBBBBAa
    on sxBBBBBB if gxBBBBBB do { axBBBBBB, axAaBBAa } enter txBBBBBB
    on sq2_long_name_for_ordering if gq2_long_name_for_ordering do { aq2_long_name_for_ordering, axAaBBAa } enter tq2_long_name_for_ordering
    on sq0_long_name_for_ordering if gq0_long_name_for_ordering do { aq0_long_name_for_ordering, axAaBBAa } enter tq0_long_name_for_ordering
    on sq1_long_name_for_ordering if gq1_long_name_for_ordering do { aq1_long_name_for_ordering, axAaBBAa } enter tq1_long_name_for_ordering
    on sq8_long_name_for_ordering if gq8_long_name_for_ordering do { aq8_long_name_for_ordering, axAaBBAa } enter tq8_long_name_for_ordering
    on sxAaAaBB if gxAaAaBB do { axAaAaBB, axAaBBAa } enter txAaAaBB
    on sxAaBBBB if gxAaBBBB do { axAaBBBB, axAaBBAa } enter txAaBBBB
    on sxAaBBAa if gxAaBBAa do { axAaBBAa, axAaBBAa } enter txAaBBAa
  }
}
active component C {
  state machine instance mxAaAaAa: M
  state machine instance mq4_long_name_for_ordering: M
  state machine instance mq6_long_name_for_ordering: M
  state machine instance mq7_long_name_for_ordering: M
  state machine instance mq3_long_name_for_ordering: M
  state machine instance mxBBAaAa: M
}
instance c: C base id 0x100 queue size 10 stack size 100 priority 1
