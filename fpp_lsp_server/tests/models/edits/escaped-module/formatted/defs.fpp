module Fw {
    port Time
    port Tlm
}

passive component C {
    time get port timeGetOut
    telemetry port tlmOut
    telemetry T: U32
    telemetry U: U32
}
