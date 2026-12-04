module Svc { port Ping(key: U32) }
module Svc { passive component Health {
 sync input port pingIn: Svc.Ping
 output port AaBBAa: [3] Svc.Ping
 output port BBBB: [1] Svc.Ping
 output port BB2: [2] Svc.Ping
 output port BBAa: [3] Svc.Ping
 output port AaAa: [1] Svc.Ping
 output port Aa5: [2] Svc.Ping
} }
instance c: Svc.Health base id 0x200
instance d: Svc.Health base id 0x300
deployment topology T { instance c
 instance d
 connections X {
  c.AaBBAa -> d.pingIn
  c.BBBB -> d.pingIn
  c.BB2 -> d.pingIn
  d.BB2 -> c.pingIn
  c.BBAa -> d.pingIn
  c.Aa5 -> d.pingIn
 } }
