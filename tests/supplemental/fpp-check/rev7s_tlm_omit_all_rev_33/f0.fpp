# valid: one channel per instance, half in a packet, half omitted, in reverse order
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
}
instance z033: C base id 256
instance z032: C base id 512
instance z031: C base id 768
instance z030: C base id 1024
instance z029: C base id 1280
instance z028: C base id 1536
instance z027: C base id 1792
instance z026: C base id 2048
instance z025: C base id 2304
instance z024: C base id 2560
instance z023: C base id 2816
instance z022: C base id 3072
instance z021: C base id 3328
instance z020: C base id 3584
instance z019: C base id 3840
instance z018: C base id 4096
instance z017: C base id 4352
instance z016: C base id 4608
instance z015: C base id 4864
instance z014: C base id 5120
instance z013: C base id 5376
instance z012: C base id 5632
instance z011: C base id 5888
instance z010: C base id 6144
instance z009: C base id 6400
instance z008: C base id 6656
instance z007: C base id 6912
instance z006: C base id 7168
instance z005: C base id 7424
instance z004: C base id 7680
instance z003: C base id 7936
instance z002: C base id 8192
instance z001: C base id 8448
deployment topology T {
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
  telemetry packets Pk {
    packet P0 id 0 group 0 {
      z018.T
      z019.T
      z020.T
      z021.T
      z022.T
      z023.T
      z024.T
      z025.T
      z026.T
      z027.T
      z028.T
      z029.T
      z030.T
      z031.T
      z032.T
      z033.T
    }
  } omit {
    z001.T
    z002.T
    z003.T
    z004.T
    z005.T
    z006.T
    z007.T
    z008.T
    z009.T
    z010.T
    z011.T
    z012.T
    z013.T
    z014.T
    z015.T
    z016.T
    z017.T
  }
}
