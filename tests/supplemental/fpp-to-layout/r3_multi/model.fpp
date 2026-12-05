module M {
  active component C {
    include "comp_ports.inc"
    async command K
    telemetry t: U8
    product record r: U8
    product container k
  }
  instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
  instance d: C base id 0x1000 queue size 10 stack size 1024 priority 1
  topology Base { instance c }
  deployment topology T { import Base
    instance d }
  deployment topology U { instance d
    telemetry packets Zeta { packet P group 0 { d.t } }
    telemetry packets alpha { packet P group 0 { d.t } }
    telemetry packets Alpha { packet P group 0 { d.t } }
    telemetry packets _a { packet P group 0 { d.t } }
    telemetry packets Z { packet P group 0 { d.t } }
  }
  module N { deployment topology T2 { instance M.c } 
    system S_x: M.T }
}
deployment topology $topology { instance M.c }
