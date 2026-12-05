module Svc { port Ping(key: U32) }
module Svc { passive component Health {
 sync input port pingIn: Svc.Ping
 output port AaBBBB: [3] Svc.Ping
 output port Aa: [1] Svc.Ping
 output port BBAa2: [2] Svc.Ping
 output port BBBBBB: [1] Svc.Ping
 output port BBAaAa5: [2] Svc.Ping
} }
instance c: Svc.Health base id 0x200
instance d: Svc.Health base id 0x300
deployment topology T { instance c
 instance d
 connections X {
  c.AaBBBB -> d.pingIn
  d.BBAa2 -> c.pingIn
  d.BBBBBB -> c.pingIn
 } }
