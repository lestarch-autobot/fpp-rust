dictionary struct BBBBBBBB { Aa: U8, BB: U8 }
dictionary struct BBBBBBAa { Aa: U8, BB: U8 }
dictionary struct BBBBAaBB { Aa: U8, BB: U8 }
dictionary struct BBBBAaAa { Aa: U8, BB: U8 }
dictionary struct BBAaBBBB { Aa: U8, BB: U8 }
dictionary struct BBAaBBAa { Aa: U8, BB: U8 }
dictionary struct BBAaAaBB { Aa: U8, BB: U8 }
dictionary struct BBAaAaAa { Aa: U8, BB: U8 }
dictionary struct AaBBBBBB { Aa: U8, BB: U8 }
dictionary struct AaBBBBAa { Aa: U8, BB: U8 }
dictionary struct AaBBAaBB { Aa: U8, BB: U8 }
dictionary struct AaBBAaAa { Aa: U8, BB: U8 }
dictionary struct AaAaBBBB { Aa: U8, BB: U8 }
dictionary struct AaAaBBAa { Aa: U8, BB: U8 }
dictionary struct AaAaAaBB { Aa: U8, BB: U8 }
dictionary struct AaAaAaAa { Aa: U8, BB: U8 }
dictionary struct BBBBBB { Aa: U8, BB: U8 }
dictionary struct BBBBAa { Aa: U8, BB: U8 }
dictionary struct BBAaBB { Aa: U8, BB: U8 }
dictionary struct BBAaAa { Aa: U8, BB: U8 }
dictionary struct AaBBBB { Aa: U8, BB: U8 }
dictionary struct AaBBAa { Aa: U8, BB: U8 }
dictionary struct AaAaBB { Aa: U8, BB: U8 }
dictionary struct AaAaAa { Aa: U8, BB: U8 }
dictionary struct BBBB { Aa: U8, BB: U8 }
dictionary struct BBAa { Aa: U8, BB: U8 }
dictionary struct AaBB { Aa: U8, BB: U8 }
dictionary struct AaAa { Aa: U8, BB: U8 }
dictionary struct BB { Aa: U8, BB: U8 }
dictionary struct Aa { Aa: U8, BB: U8 }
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
