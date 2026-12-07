# valid: containers and records with these names and explicit ids in reverse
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
  product get port productGetOut
  product send port productSendOut
  product record rz033: U32 id 33
  product container dz033 id 33 default priority 0
  product record rz032: U32 id 32
  product container dz032 id 32 default priority 1
  product record rz031: U32 id 31
  product container dz031 id 31 default priority 2
  product record rz030: U32 id 30
  product container dz030 id 30 default priority 3
  product record rz029: U32 id 29
  product container dz029 id 29 default priority 4
  product record rz028: U32 id 28
  product container dz028 id 28 default priority 5
  product record rz027: U32 id 27
  product container dz027 id 27 default priority 6
  product record rz026: U32 id 26
  product container dz026 id 26 default priority 7
  product record rz025: U32 id 25
  product container dz025 id 25 default priority 8
  product record rz024: U32 id 24
  product container dz024 id 24 default priority 9
  product record rz023: U32 id 23
  product container dz023 id 23 default priority 10
  product record rz022: U32 id 22
  product container dz022 id 22 default priority 11
  product record rz021: U32 id 21
  product container dz021 id 21 default priority 12
  product record rz020: U32 id 20
  product container dz020 id 20 default priority 13
  product record rz019: U32 id 19
  product container dz019 id 19 default priority 14
  product record rz018: U32 id 18
  product container dz018 id 18 default priority 15
  product record rz017: U32 id 17
  product container dz017 id 17 default priority 16
  product record rz016: U32 id 16
  product container dz016 id 16 default priority 17
  product record rz015: U32 id 15
  product container dz015 id 15 default priority 18
  product record rz014: U32 id 14
  product container dz014 id 14 default priority 19
  product record rz013: U32 id 13
  product container dz013 id 13 default priority 20
  product record rz012: U32 id 12
  product container dz012 id 12 default priority 21
  product record rz011: U32 id 11
  product container dz011 id 11 default priority 22
  product record rz010: U32 id 10
  product container dz010 id 10 default priority 23
  product record rz009: U32 id 9
  product container dz009 id 9 default priority 24
  product record rz008: U32 id 8
  product container dz008 id 8 default priority 25
  product record rz007: U32 id 7
  product container dz007 id 7 default priority 26
  product record rz006: U32 id 6
  product container dz006 id 6 default priority 27
  product record rz005: U32 id 5
  product container dz005 id 5 default priority 28
  product record rz004: U32 id 4
  product container dz004 id 4 default priority 29
  product record rz003: U32 id 3
  product container dz003 id 3 default priority 30
  product record rz002: U32 id 2
  product container dz002 id 2 default priority 31
  product record rz001: U32 id 1
  product container dz001 id 1 default priority 32
}
instance c: C base id 0x100
topology T {
  instance c
}
