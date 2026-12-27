module M {

    deployment topology T {
        instance $port.$module.c1
        instance $port.$queue
        telemetry packets P {
            packet A id 1 group 1 {
                $port.$module.c1.T
            }
        } omit {
            $port.$module.c1.U
            $port.$queue.T
            $port.$queue.U
        }
    }

}
