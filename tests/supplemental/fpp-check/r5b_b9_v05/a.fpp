passive component C { telemetry T: U32
 telemetry U: U32
 telemetry port t
 time get port ti }
instance c: C base id 1
instance d: C base id 0x100
topology A { instance c }
deployment topology D { instance A
 telemetry packets P { packet X { c.T } } omit { c.U c.T } }
