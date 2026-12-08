dictionary constant K1 = "abcd e f﻿g"
@ ann    	 tab
dictionary constant K2 = "\q \\ \" / 😀 ￿"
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
  telemetry T: U8
  event E severity fatal format "\x01{{\x7f}}%d %s"
}
instance c: C base id 0x100
deployment topology T { instance c }
