port P
port Q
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
  output port zeta: Q
  output port alpha: Q
  output port mu: Q
  output port beta: Q
  output port kappa: Q
  output port omega: Q
  output port gamma: Q
}
instance c: C base id 0x100
topology A implements I {
  instance c
  port zeta = c.zeta
  port alpha = c.alpha
  port mu = c.mu
  port beta = c.beta
  port kappa = c.kappa
  port omega = c.omega
  port gamma = c.gamma
}
