module A {
    instance c1: C base id 0x100
    module A {
        instance c2: C base id 0x200
        deployment topology T {
            instance c1
            instance c2
            telemetry packets P {
                packet A id 1 group 1 {
                    c1.T
                    c2.T
                }
            } omit {
                c2.U
                c1.U
            }
        }
    }
}
