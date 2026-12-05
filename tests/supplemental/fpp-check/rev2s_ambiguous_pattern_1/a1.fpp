module Svc { port Ping }
passive component H { sync input port pIn: Svc.Ping
 output port pOut: Svc.Ping }
passive component C {
 output port AaBBAa: Svc.Ping
 output port BBBB: Svc.Ping
 sync input port BB2: Svc.Ping
 output port BBAa: Svc.Ping
}
instance h: H base id 0x100
instance c: C base id 0x200
topology T { instance h
 instance c
 health connections instance h { c } }
