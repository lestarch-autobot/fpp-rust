passive component C { telemetry T: U32
 telemetry port t
 time get port ti }
instance c: C base id 1
deployment topology T { instance c
 telemetry packets P { packet A id 4294967296 group 4294967296 { c.T } } }
