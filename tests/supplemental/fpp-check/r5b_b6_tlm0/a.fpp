passive component C { telemetry T: U32
 telemetry port t
 time get port ti }
instance c: C base id 1
deployment topology T { instance c
 telemetry packets P { packet A id 0xFFFFFFFFFFFF group -1 { c.T } 
 packet B { c.T } } omit { c.T } } }
