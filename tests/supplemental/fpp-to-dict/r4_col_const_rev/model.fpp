dictionary constant BBBBBBBB = 0
dictionary constant BBBBBBAa = 1
dictionary constant BBBBAaBB = 2
dictionary constant BBBBAaAa = 3
dictionary constant BBAaBBBB = 4
dictionary constant BBAaBBAa = 5
dictionary constant BBAaAaBB = 6
dictionary constant BBAaAaAa = 7
dictionary constant AaBBBBBB = 8
dictionary constant AaBBBBAa = 9
dictionary constant AaBBAaBB = 10
dictionary constant AaBBAaAa = 11
dictionary constant AaAaBBBB = 12
dictionary constant AaAaBBAa = 13
dictionary constant AaAaAaBB = 14
dictionary constant AaAaAaAa = 15
dictionary constant BBBBBB = 16
dictionary constant BBBBAa = 17
dictionary constant BBAaBB = 18
dictionary constant BBAaAa = 19
dictionary constant AaBBBB = 20
dictionary constant AaBBAa = 21
dictionary constant AaAaBB = 22
dictionary constant AaAaAa = 23
dictionary constant BBBB = 24
dictionary constant BBAa = 25
dictionary constant AaBB = 26
dictionary constant AaAa = 27
dictionary constant BB = 28
dictionary constant Aa = 29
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
