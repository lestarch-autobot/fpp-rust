module M {
    instance c: C base id 0x100
}
module N {
    instance c: C base id 0x200
    deployment topology T {
        instance c
        instance M.c
        telemetry packets P {
            packet A id 1 group 1 {
                c.T
            }
        } omit {
            M.c.T
            M.c.U
            c.U
        }
    }
}
