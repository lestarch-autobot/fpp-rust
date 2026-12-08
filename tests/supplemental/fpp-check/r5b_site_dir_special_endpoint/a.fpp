port P
module Fw { port Time }
passive component C { time get port t
 sync input port p: P }
instance c: C base id 1
topology T { instance c
 connections K { c.t -> c.p } }
