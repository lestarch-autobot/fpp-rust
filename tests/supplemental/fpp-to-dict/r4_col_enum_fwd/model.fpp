dictionary enum Aa { Aa, BB }
dictionary enum BB { Aa, BB }
dictionary enum AaAa { Aa, BB }
dictionary enum AaBB { Aa, BB }
dictionary enum BBAa { Aa, BB }
dictionary enum BBBB { Aa, BB }
dictionary enum AaAaAa { Aa, BB }
dictionary enum AaAaBB { Aa, BB }
dictionary enum AaBBAa { Aa, BB }
dictionary enum AaBBBB { Aa, BB }
dictionary enum BBAaAa { Aa, BB }
dictionary enum BBAaBB { Aa, BB }
dictionary enum BBBBAa { Aa, BB }
dictionary enum BBBBBB { Aa, BB }
dictionary enum AaAaAaAa { Aa, BB }
dictionary enum AaAaAaBB { Aa, BB }
dictionary enum AaAaBBAa { Aa, BB }
dictionary enum AaAaBBBB { Aa, BB }
dictionary enum AaBBAaAa { Aa, BB }
dictionary enum AaBBAaBB { Aa, BB }
dictionary enum AaBBBBAa { Aa, BB }
dictionary enum AaBBBBBB { Aa, BB }
dictionary enum BBAaAaAa { Aa, BB }
dictionary enum BBAaAaBB { Aa, BB }
dictionary enum BBAaBBAa { Aa, BB }
dictionary enum BBAaBBBB { Aa, BB }
dictionary enum BBBBAaAa { Aa, BB }
dictionary enum BBBBAaBB { Aa, BB }
dictionary enum BBBBBBAa { Aa, BB }
dictionary enum BBBBBBBB { Aa, BB }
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
