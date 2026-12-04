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
  connections Galpha { zeta.o -> alpha.i }
  connections Gmu { zeta.o -> mu.i }
  connections Gbeta { zeta.o -> beta.i }
  connections Gkappa { zeta.o -> kappa.i }
  connections Gomega { zeta.o -> omega.i }
  connections Ggamma { zeta.o -> gamma.i }
}
