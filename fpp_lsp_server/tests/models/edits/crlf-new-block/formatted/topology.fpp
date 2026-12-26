instance c1: C base id 0x100
deployment topology T {
    instance c1
    telemetry packets P {
        packet A id 1 group 1 {
            c1.T
        }
    } omit {
        c1.U
    }
}
