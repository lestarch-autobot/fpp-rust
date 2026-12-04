port P
interface I {
  output port zeta: P
  output port alpha: P
  output port mu: P
  output port beta: P
  output port kappa: P
  output port omega: P
  output port gamma: P
}
passive component C {
  output port zeta: P
  output port alpha: P
  output port mu: P
  output port beta: P
  output port kappa: P
  output port omega: P
  output port gamma: P
  import I
}
