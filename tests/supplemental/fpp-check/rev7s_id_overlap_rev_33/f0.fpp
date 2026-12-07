# every instance has the same base identifier
passive component C {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  telemetry port tlmOut
  time get port timeGetOut
  param get port prmGetOut
  param set port prmSetOut
  telemetry T: U32
  event E severity activity high format "e"
  sync command K
}
instance z033: C base id 0x100
instance z032: C base id 0x100
instance z031: C base id 0x100
instance z030: C base id 0x100
instance z029: C base id 0x100
instance z028: C base id 0x100
instance z027: C base id 0x100
instance z026: C base id 0x100
instance z025: C base id 0x100
instance z024: C base id 0x100
instance z023: C base id 0x100
instance z022: C base id 0x100
instance z021: C base id 0x100
instance z020: C base id 0x100
instance z019: C base id 0x100
instance z018: C base id 0x100
instance z017: C base id 0x100
instance z016: C base id 0x100
instance z015: C base id 0x100
instance z014: C base id 0x100
instance z013: C base id 0x100
instance z012: C base id 0x100
instance z011: C base id 0x100
instance z010: C base id 0x100
instance z009: C base id 0x100
instance z008: C base id 0x100
instance z007: C base id 0x100
instance z006: C base id 0x100
instance z005: C base id 0x100
instance z004: C base id 0x100
instance z003: C base id 0x100
instance z002: C base id 0x100
instance z001: C base id 0x100
topology T {
  instance z033
  instance z032
  instance z031
  instance z030
  instance z029
  instance z028
  instance z027
  instance z026
  instance z025
  instance z024
  instance z023
  instance z022
  instance z021
  instance z020
  instance z019
  instance z018
  instance z017
  instance z016
  instance z015
  instance z014
  instance z013
  instance z012
  instance z011
  instance z010
  instance z009
  instance z008
  instance z007
  instance z006
  instance z005
  instance z004
  instance z003
  instance z002
  instance z001
}
