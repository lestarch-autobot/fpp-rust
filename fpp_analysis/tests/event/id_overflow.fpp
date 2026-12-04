# Identifiers are arbitrary-precision integers, as in the reference: event F
# gets the default identifier after the 127-bit identifier of event E.

module Fw {
  port Log
  port LogText
  port Time
}

passive component C {

  event port eventOut

  text event port textEventOut

  time get port timeGetOut

  event E severity activity low id 0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF format ""

  event F severity activity low format ""

}
