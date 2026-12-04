port P
passive component C {
  output port o: [40] P
  sync input port i: [40] P
}
instance zeta: C base id 256
instance alpha: C base id 512
instance mu: C base id 768
instance beta: C base id 1024
instance kappa: C base id 1280
instance omega: C base id 1536
instance gamma: C base id 1792
instance other: C base id 0x5000
topology Top {
  instance zeta
  instance alpha
  instance mu
  instance beta
  instance kappa
  instance omega
  instance gamma
  command connections instance zeta
  time connections instance alpha
  param connections instance mu
  event connections instance beta
  telemetry connections instance kappa
  text event connections instance omega
  health connections instance gamma
}
