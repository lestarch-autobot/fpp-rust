module Ref {

    deployment topology Ref {
        instance c1
        instance Other.c2
        telemetry packets P {
            packet A id 1 group 1 {
                c1.T
            }
        } omit {
            Other.c2.T
            Other.c2.U
            c1.U
        }
    }

}
