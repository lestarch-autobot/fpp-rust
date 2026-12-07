dictionary constant KA = [1, 2]
dictionary constant KS = {a = 1, b = [1.0, 2]}
enum E {A, B}
dictionary constant KE = E.B
dictionary constant KN = [[1],[2]]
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
  
}
instance c: C base id 0x100
deployment topology T { instance c }
