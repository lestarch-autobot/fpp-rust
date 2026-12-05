module Ete {
  instance c1: Cmp base id 0x1000 queue size 10 stack size 4096 priority 30 cpu 1 {
    phase Fpp.ToCpp.Phases.configObjects """
    // config "quoted" \n é
    """
  }
  instance c2: Cmp base id 0x2000 queue size 10
  deployment topology Top {
    instance c1
    instance c2
    connections A { c1.pOut[0] -> c2.pIn, c2.pOut -> c1.pSync }
  }
}
