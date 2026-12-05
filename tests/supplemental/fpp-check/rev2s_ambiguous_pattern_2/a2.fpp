module Svc { port Ping }
passive component H { sync input port pIn: Svc.Ping
 output port pOut: Svc.Ping }
passive component C {
 output port Aa: Svc.Ping
 sync input port BB1: Svc.Ping
}
instance h: H base id 0x100
instance c: C base id 0x200
topology T { instance h
 instance c
 health connections instance h { c } }
