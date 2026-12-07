passive component C { telemetry T: U32
 telemetry U: U32
 telemetry port t
 time get port ti }
instance c: C base id 1
instance d: C base id 0x100
topology A { instance c }
topology B { instance A }
deployment topology D { instance B
 instance d
 telemetry packets P { packet X { d.T d.U } } }
