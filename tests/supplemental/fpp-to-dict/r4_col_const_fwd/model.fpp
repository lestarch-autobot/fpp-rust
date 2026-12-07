dictionary constant Aa = 0
dictionary constant BB = 1
dictionary constant AaAa = 2
dictionary constant AaBB = 3
dictionary constant BBAa = 4
dictionary constant BBBB = 5
dictionary constant AaAaAa = 6
dictionary constant AaAaBB = 7
dictionary constant AaBBAa = 8
dictionary constant AaBBBB = 9
dictionary constant BBAaAa = 10
dictionary constant BBAaBB = 11
dictionary constant BBBBAa = 12
dictionary constant BBBBBB = 13
dictionary constant AaAaAaAa = 14
dictionary constant AaAaAaBB = 15
dictionary constant AaAaBBAa = 16
dictionary constant AaAaBBBB = 17
dictionary constant AaBBAaAa = 18
dictionary constant AaBBAaBB = 19
dictionary constant AaBBBBAa = 20
dictionary constant AaBBBBBB = 21
dictionary constant BBAaAaAa = 22
dictionary constant BBAaAaBB = 23
dictionary constant BBAaBBAa = 24
dictionary constant BBAaBBBB = 25
dictionary constant BBBBAaAa = 26
dictionary constant BBBBAaBB = 27
dictionary constant BBBBBBAa = 28
dictionary constant BBBBBBBB = 29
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
