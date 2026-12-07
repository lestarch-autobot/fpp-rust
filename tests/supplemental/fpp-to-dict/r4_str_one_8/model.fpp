dictionary constant s = "/ </script> \u0041"
@ ann "/ </script> \u0041"
dictionary array A = [2] string default "/ </script> \u0041" format "{}"
passive component C {

  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut


}
instance c: C base id 0x100
deployment topology T {
  instance c

}
