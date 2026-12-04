module Svc { port Ping }
passive component H { sync input port pIn: Svc.Ping
 output port pOut: Svc.Ping }
passive component C {
 sync input port BBAaBB: Svc.Ping
 output port Aa: Svc.Ping
 sync input port BB: [2] Svc.Ping
 output port AaAaAa: Svc.Ping
 output port BB5: Svc.Ping
}
instance h: H base id 0x100
instance c: C base id 0x200
topology T { instance h
 instance c
 health connections instance h { c } }
