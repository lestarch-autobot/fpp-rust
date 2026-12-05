passive component C { telemetry port tlmOut
  time get port timeGetOut
  include "p3.fppi" }
instance c: C base id 1
topology T { instance c
 telemetry packets P { packet A id 0 group 0 { c.ch } } omit { c.ch2 } }
