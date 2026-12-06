module Fw {
  port Time(ref t: U32)
  port DpRequest(a: U32)
  port DpResponse(a: U32)
  port DpSend(a: U32)
}
type FwSizeStoreType = U16
constant FW_FIXED_LENGTH_STRING_SIZE = 256
