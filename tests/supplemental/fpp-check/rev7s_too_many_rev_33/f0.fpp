# every instance has an output port connected twice at the same number
passive component C {
  output port o: [2] P
  sync input port i: P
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
    z033.o[0] -> z033.i
    z033.o[0] -> z001.i
    z032.o[0] -> z033.i
    z032.o[0] -> z001.i
    z031.o[0] -> z033.i
    z031.o[0] -> z001.i
    z030.o[0] -> z033.i
    z030.o[0] -> z001.i
    z029.o[0] -> z033.i
    z029.o[0] -> z001.i
    z028.o[0] -> z033.i
    z028.o[0] -> z001.i
    z027.o[0] -> z033.i
    z027.o[0] -> z001.i
    z026.o[0] -> z033.i
    z026.o[0] -> z001.i
    z025.o[0] -> z033.i
    z025.o[0] -> z001.i
    z024.o[0] -> z033.i
    z024.o[0] -> z001.i
    z023.o[0] -> z033.i
    z023.o[0] -> z001.i
    z022.o[0] -> z033.i
    z022.o[0] -> z001.i
    z021.o[0] -> z033.i
    z021.o[0] -> z001.i
    z020.o[0] -> z033.i
    z020.o[0] -> z001.i
    z019.o[0] -> z033.i
    z019.o[0] -> z001.i
    z018.o[0] -> z033.i
    z018.o[0] -> z001.i
    z017.o[0] -> z033.i
    z017.o[0] -> z001.i
    z016.o[0] -> z033.i
    z016.o[0] -> z001.i
    z015.o[0] -> z033.i
    z015.o[0] -> z001.i
    z014.o[0] -> z033.i
    z014.o[0] -> z001.i
    z013.o[0] -> z033.i
    z013.o[0] -> z001.i
    z012.o[0] -> z033.i
    z012.o[0] -> z001.i
    z011.o[0] -> z033.i
    z011.o[0] -> z001.i
    z010.o[0] -> z033.i
    z010.o[0] -> z001.i
    z009.o[0] -> z033.i
    z009.o[0] -> z001.i
    z008.o[0] -> z033.i
    z008.o[0] -> z001.i
    z007.o[0] -> z033.i
    z007.o[0] -> z001.i
    z006.o[0] -> z033.i
    z006.o[0] -> z001.i
    z005.o[0] -> z033.i
    z005.o[0] -> z001.i
    z004.o[0] -> z033.i
    z004.o[0] -> z001.i
    z003.o[0] -> z033.i
    z003.o[0] -> z001.i
    z002.o[0] -> z033.i
    z002.o[0] -> z001.i
    z001.o[0] -> z033.i
    z001.o[0] -> z001.i
  }
}
