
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

  event e0(a: U32) severity activity high format "{}"
  event e1(a: U32) severity activity high format "{{}} {}"
  event e2(a: U32) severity activity high format "{x}"
  event e3(a: U32) severity activity high format "{.3f}"
  event e4(a: U32) severity activity high format "{c} é"
  event e5(a: U32) severity activity high format "{} \" \\"
  event e6(a: U32) severity activity high format "{d}{}"
  event e7(a: U32) severity activity high format "{}}}"
  event e8(a: U32) severity activity high format "%d {}"
  event e9(a: U32) severity activity high format "{} 	 tab"
}
instance c: C base id 0x100
deployment topology T {
  instance c

}
