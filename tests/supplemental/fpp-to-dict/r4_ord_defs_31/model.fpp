dictionary constant E = 0
dictionary enum W: U64 { A = 1, B = 2 }
dictionary struct jR { x: U64, y: [3] string size 3 }
dictionary array i = [4] string
dictionary type I = string size 3
module M5 { dictionary constant ijVcQdioIUCH = 5
 module ijVcQdioIUCHm { dictionary array ijVcQdioIUCH = [2] U8 } }
dictionary constant nL = 6
dictionary enum h: U8 { A = 7, B = 8 }
dictionary struct X { x: U64, y: [3] string size 9 }
dictionary array vm = [2] bool
dictionary type v = bool
module M11 { dictionary constant xM = 11
 module xMm { dictionary array xM = [2] U8 } }
dictionary constant n = 12
dictionary enum nALQJ: I16 { A = 13, B = 14 }
dictionary struct d { x: U8, y: [3] string size 15 }
dictionary array lwinjYybfVHC = [4] U8
dictionary type ZnnYB = F64
module M17 { dictionary constant xmvP_ = 17
 module xmvP_m { dictionary array xmvP_ = [2] U8 } }
dictionary constant q = 9.0
dictionary enum sv: I16 { A = 19, B = 20 }
dictionary struct zEP { x: U64, y: [3] string size 21 }
dictionary array unVgY = [2] string
dictionary type tlJNIRsflmbY = F64
module M23 { dictionary constant xSg = 23
 module xSgm { dictionary array xSg = [2] U8 } }
dictionary constant zstPm = -24
dictionary enum D: I32 { A = 25, B = 26 }
dictionary struct Z { x: U32, y: [3] string size 27 }
dictionary array Cz = [4] string
dictionary type dJThrgOhmmvk = string size 3
module M29 { dictionary constant jEdFN = 29
 module jEdFNm { dictionary array jEdFN = [2] U8 } }
dictionary constant GrxNFOLchFiZ = 15.0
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
