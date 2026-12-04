# Identifiers are arbitrary-precision integers, as in the reference: the ID
# range of this instance starts at a 127-bit base identifier.

module Fw {
  port Tlm
  port Time
}

passive component C {

  telemetry port tlmOut

  time get port timeGetOut

  telemetry T0: U32

  telemetry T1: U32

}

instance c: C base id 0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
