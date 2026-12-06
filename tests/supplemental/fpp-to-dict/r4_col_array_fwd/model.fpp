dictionary array Aa = [2] U8
dictionary array BB = [2] U8
dictionary array AaAa = [2] U8
dictionary array AaBB = [2] U8
dictionary array BBAa = [2] U8
dictionary array BBBB = [2] U8
dictionary array AaAaAa = [2] U8
dictionary array AaAaBB = [2] U8
dictionary array AaBBAa = [2] U8
dictionary array AaBBBB = [2] U8
dictionary array BBAaAa = [2] U8
dictionary array BBAaBB = [2] U8
dictionary array BBBBAa = [2] U8
dictionary array BBBBBB = [2] U8
dictionary array AaAaAaAa = [2] U8
dictionary array AaAaAaBB = [2] U8
dictionary array AaAaBBAa = [2] U8
dictionary array AaAaBBBB = [2] U8
dictionary array AaBBAaAa = [2] U8
dictionary array AaBBAaBB = [2] U8
dictionary array AaBBBBAa = [2] U8
dictionary array AaBBBBBB = [2] U8
dictionary array BBAaAaAa = [2] U8
dictionary array BBAaAaBB = [2] U8
dictionary array BBAaBBAa = [2] U8
dictionary array BBAaBBBB = [2] U8
dictionary array BBBBAaAa = [2] U8
dictionary array BBBBAaBB = [2] U8
dictionary array BBBBBBAa = [2] U8
dictionary array BBBBBBBB = [2] U8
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
