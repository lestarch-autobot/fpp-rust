module Svc { port Ping(key: U32) }
module Svc { passive component Health {
 sync input port pingIn: Svc.Ping
 output port Aa: [1] Svc.Ping
 output port BB1: [2] Svc.Ping
 output port BB: [2] Svc.Ping
 output port BBBBBB: [2] Svc.Ping
} }
instance c: Svc.Health base id 0x200
instance d: Svc.Health base id 0x300
deployment topology T { instance c
 instance d
 connections X {
  d.Aa -> c.pingIn
  d.BB1 -> c.pingIn
  c.BB -> d.pingIn
  d.BB -> c.pingIn
  c.BBBBBB -> d.pingIn
  d.BBBBBB -> c.pingIn
 } }
