passive component C { telemetry T: U32
 telemetry U: U32
 telemetry port t
 time get port ti }
instance c: C base id 1
instance d: C base id 0x100
deployment topology D { instance c
 telemetry packets P { packet X group 0 { c.T }
 packet Y group 255 { c.U } } omit { c.T } }
