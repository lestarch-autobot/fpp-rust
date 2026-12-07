dictionary type BBBBBBBB = U8
dictionary type BBBBBBAa = U8
dictionary type BBBBAaBB = U8
dictionary type BBBBAaAa = U8
dictionary type BBAaBBBB = U8
dictionary type BBAaBBAa = U8
dictionary type BBAaAaBB = U8
dictionary type BBAaAaAa = U8
dictionary type AaBBBBBB = U8
dictionary type AaBBBBAa = U8
dictionary type AaBBAaBB = U8
dictionary type AaBBAaAa = U8
dictionary type AaAaBBBB = U8
dictionary type AaAaBBAa = U8
dictionary type AaAaAaBB = U8
dictionary type AaAaAaAa = U8
dictionary type BBBBBB = U8
dictionary type BBBBAa = U8
dictionary type BBAaBB = U8
dictionary type BBAaAa = U8
dictionary type AaBBBB = U8
dictionary type AaBBAa = U8
dictionary type AaAaBB = U8
dictionary type AaAaAa = U8
dictionary type BBBB = U8
dictionary type BBAa = U8
dictionary type AaBB = U8
dictionary type AaAa = U8
dictionary type BB = U8
dictionary type Aa = U8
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
