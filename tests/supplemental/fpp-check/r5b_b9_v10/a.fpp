passive component C { telemetry T: U32
 telemetry U: U32
 telemetry port t
 time get port ti }
instance c: C base id 1
instance d: C base id 0x100
interface I { telemetry port t }
module template M(instance x: I) { topology D { instance x } }
module N { expand M(instance c) }
deployment topology E { instance N.D
 telemetry packets P { packet X { c.T c.U x.T } } }
