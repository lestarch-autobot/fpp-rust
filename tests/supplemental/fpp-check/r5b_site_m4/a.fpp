port P
active component C {
  output port a: [2] P
  internal port b
}
instance c: C base id 1 queue size 1
topology T { instance c
 connections K { c.b -> c.a } }
