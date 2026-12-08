passive component C { telemetry T: U32
 telemetry port t
 time get port ti }
instance c: C base id 1
deployment topology T { instance c
 telemetry packets P { packet A id 1 group 1.5 { c.T c.T } 
 packet A id 1 group 2 { } } }
