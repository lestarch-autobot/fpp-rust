state machine M {
  guard g
  initial enter zeta
  choice zeta { if g enter alpha else enter zeta }
  choice alpha { if g enter mu else enter alpha }
  choice mu { if g enter beta else enter mu }
  choice beta { if g enter kappa else enter beta }
  choice kappa { if g enter omega else enter kappa }
  choice omega { if g enter gamma else enter omega }
  choice gamma { if g enter zeta else enter gamma }
}
