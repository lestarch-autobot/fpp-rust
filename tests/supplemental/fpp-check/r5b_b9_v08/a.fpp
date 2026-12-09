passive component C { telemetry T: U32
 telemetry U: U32
 telemetry port t
 time get port ti }
instance c: C base id 1
instance d: C base id 0x100
interface I { telemetry port t
 time get port ti }
module template M(instance x: I) { deployment topology D { instance x
 telemetry packets P { packet X { } } } }
module N { expand M(instance c) }
