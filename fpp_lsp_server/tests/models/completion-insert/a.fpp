module $module {
    constant $constant = 1
    constant plain = 2
    enum $enum {
        $type
        $port
    }
    type $type
    array $array = [3] U32
    struct $struct {
        $instance: U32
        $topology: $array
    }
    port $port(a: U32)
    state machine $state {
        action $action
        guard $guard
        signal $signal
        initial enter $initial
        state $initial {
            on $signal if $guard do { $action } enter $choice
        }
        choice $choice {
            if $guard enter $initial else enter $initial
        }
    }
    passive component $component {
        telemetry port tlmOut
        time get port timeGetOut
        telemetry $telemetry: U32
        telemetry $event: $array
        sync input port $input: $port
        output port $output: [2] $port
    }
    instance $instance: $component base id 0x100
    instance $queue: $component base id 0x200
    module $import {
        instance $id: $component base id 0x300
    }
    deployment topology $topology {
        instance $instance
        instance $queue
        instance $import.$id
        connections $connections {
            $instance.$output[0] -> $queue.$input
        }
        telemetry packets $packets {
            packet $packet id 0 group 0 {
                $instance.$telemetry
            }
        } omit {
            $instance.$event
            $queue.$telemetry
            $queue.$event
            $import.$id.$telemetry
            $import.$id.$event
        }
    }
}
