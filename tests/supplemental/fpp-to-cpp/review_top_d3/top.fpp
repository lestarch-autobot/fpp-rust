instance a1: N.Active base id 0x100 queue size 1
module MA { deployment topology T { instance a1
 telemetry packets P { packet X group 0 { a1.T1, a1.T2, a1.T3, a1.T4, a1.T5, a1.T6 } } } }
module MB { deployment topology T { instance a1
 telemetry packets P { packet X group 0 { a1.T1, a1.T2, a1.T3, a1.T4, a1.T5, a1.T6 } } } }
