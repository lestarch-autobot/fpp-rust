@ Names with the letter i: their upper case depends on the language of
@ the locale of the Java runtime
module Locale {

  port Pin(index: U32)

  @ An active component whose names have an i
  active component Pilot {

    sync input port pinIn: [2] Pin
    async input port asyncIn: Pin
    guarded input port guardedIn: Pin
    output port pinOut: [3] Pin
    internal port internalIf(i: U8)

    command recv port cmdIn
    command reg port cmdRegOut
    command resp port cmdResponseOut
    event port eventOut
    text event port textEventOut
    time get port timeGetOut
    telemetry port tlmOut
    param get port prmGetOut
    param set port prmSetOut

    async command init_it(i: U32)
    sync command I_UPPER
    guarded command guarded_cmd

    event high_activity severity activity high format "high"
    event low_activity severity activity low format "low"
    event command_issued severity command format "command"
    event diagnostic_i severity diagnostic format "diagnostic"
    event fatal_i severity fatal format "fatal"
    event high_warning(i: U32) severity warning high format "warning {}"
    event low_warning severity warning low format "warning"

    telemetry limit: U32
    telemetry I_TLM: F32

    param pin: U32 default 1
    param idle: string

  }

  @ A passive component of the reviewer
  passive component C {
    sync input port pin: Pin
  }

  @ A queued component
  queued component Idle {
    async input port i: Pin
    sync input port I: Pin
  }

}
