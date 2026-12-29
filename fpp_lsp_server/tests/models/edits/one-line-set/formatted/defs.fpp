module Fw {
    port Time
    port Tlm
}

passive component C {
    time get port timeGetOut
    telemetry port tlmOut
    telemetry T: U32
    telemetry $state: U32
    telemetry $omit: U32
}
