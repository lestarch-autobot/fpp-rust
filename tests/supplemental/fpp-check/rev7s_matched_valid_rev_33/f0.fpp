# valid: matched ports to 8 peers each, automatic numbering
passive component C {
  output port o: [40] P
  sync input port i: [40] P
  match o with i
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
  connections G {
    z033.o -> z001.i
    z001.o -> z033.i
    z033.o -> z002.i
    z002.o -> z033.i
    z033.o -> z003.i
    z003.o -> z033.i
    z033.o -> z004.i
    z004.o -> z033.i
    z033.o -> z005.i
    z005.o -> z033.i
    z033.o -> z006.i
    z006.o -> z033.i
    z033.o -> z007.i
    z007.o -> z033.i
    z033.o -> z008.i
    z008.o -> z033.i
    z033.o -> z009.i
    z009.o -> z033.i
    z033.o -> z010.i
    z010.o -> z033.i
    z033.o -> z011.i
    z011.o -> z033.i
    z033.o -> z012.i
    z012.o -> z033.i
    z033.o -> z013.i
    z013.o -> z033.i
    z033.o -> z014.i
    z014.o -> z033.i
    z033.o -> z015.i
    z015.o -> z033.i
    z033.o -> z016.i
    z016.o -> z033.i
    z033.o -> z017.i
    z017.o -> z033.i
    z033.o -> z018.i
    z018.o -> z033.i
    z033.o -> z019.i
    z019.o -> z033.i
    z033.o -> z020.i
    z020.o -> z033.i
    z033.o -> z021.i
    z021.o -> z033.i
    z033.o -> z022.i
    z022.o -> z033.i
    z033.o -> z023.i
    z023.o -> z033.i
    z033.o -> z024.i
    z024.o -> z033.i
    z033.o -> z025.i
    z025.o -> z033.i
    z033.o -> z026.i
    z026.o -> z033.i
    z033.o -> z027.i
    z027.o -> z033.i
    z033.o -> z028.i
    z028.o -> z033.i
    z033.o -> z029.i
    z029.o -> z033.i
    z033.o -> z030.i
    z030.o -> z033.i
    z033.o -> z031.i
    z031.o -> z033.i
    z033.o -> z032.i
    z032.o -> z033.i
  }
}
