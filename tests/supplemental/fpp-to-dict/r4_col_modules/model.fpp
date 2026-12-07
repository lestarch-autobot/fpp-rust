module Aa { dictionary constant Aa = 1
 dictionary enum EAa { X } }
module Aa { dictionary constant BB = 1
 dictionary enum EBB { X } }
module BB { dictionary constant Aa = 1
 dictionary enum EAa { X } }
module BB { dictionary constant BB = 1
 dictionary enum EBB { X } }
module AaAa { dictionary constant Aa = 1
 dictionary enum EAa { X } }
module AaAa { dictionary constant BB = 1
 dictionary enum EBB { X } }
module BBBB { dictionary constant Aa = 1
 dictionary enum EAa { X } }
module BBBB { dictionary constant BB = 1
 dictionary enum EBB { X } }
module AaBB { dictionary constant Aa = 1
 dictionary enum EAa { X } }
module AaBB { dictionary constant BB = 1
 dictionary enum EBB { X } }
module BBAa { dictionary constant Aa = 1
 dictionary enum EAa { X } }
module BBAa { dictionary constant BB = 1
 dictionary enum EBB { X } }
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
