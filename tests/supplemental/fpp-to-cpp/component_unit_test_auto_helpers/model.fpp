module M {

  enum E { A, B }

  @ A port with arguments and a return value
  port P(
    a: U32 @< A number
    s: string size 10 @< A string
    e: E @< An enumeration
  ) -> E

  @ A port without arguments
  port Q

  @ A component whose special ports are not used
  active component Unused {

    command recv port cmdIn

    command reg port cmdRegOut

    command resp port cmdResponseOut

    event port eventOut

    text event port textEventOut

    param get port prmGetOut

    param set port prmSetOut

    telemetry port tlmOut

    time get port timeGetOut

    @ An array of async input ports
    async input port qIn: [2] Q

    @ An array of output ports with a return value
    output port pOut: [3] P

    sync input port serialIn: serial

    output port serialOut: [2] serial

  }

  @ A component that uses its special ports
  queued component Used {

    command recv port cmdIn

    command reg port cmdRegOut

    command resp port cmdResponseOut

    event port eventOut

    text event port textEventOut

    param get port prmGetOut

    param set port prmSetOut

    telemetry port tlmOut

    time get port timeGetOut

    product get port productGetOut

    product send port productSendOut

    guarded input port pIn: P

    output port qOut: Q

    @ A command with a string argument
    async command C(s: string size 20, e: E) opcode 0x10

    @ A fatal event with arguments
    event Fatal(a: U32, s: string size 5) severity fatal format "{} {}"

    @ An event without arguments
    event Warning severity warning high format "warning"

    @ A string channel
    telemetry T: string size 8

    @ A parameter
    param P1: E default E.B

    @ An external parameter
    external param P2: string size 4

    product record R: U32

    product container Container

  }

}
