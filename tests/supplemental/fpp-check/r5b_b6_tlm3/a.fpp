passive component C { telemetry T: U32
 telemetry port t
 time get port ti }
instance c: C base id 1
instance d: C base id 100
deployment topology T { instance c
 telemetry packets P { packet A { d.T c.U } } }
