module M {

    deployment topology T {
        instance $health
        instance $instance
        telemetry packets P {
            packet A id 1 group 1 {
                $health.T
            }
        } omit {
            $health.U
            $instance.T
            $instance.U
        }
    }

}
