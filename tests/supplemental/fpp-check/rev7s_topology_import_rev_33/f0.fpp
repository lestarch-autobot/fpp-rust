# a topology imports one topology per name; private and public instances mixed
passive component C {
  output port o: [40] P
  sync input port i: [40] P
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
topology Tz033 {
  instance z033
  instance z032
  connections G {
    z033.o -> z032.i
  }
  connections Hz033 {
    z032.o -> z033.i
  }
}
topology Tz032 {
  instance z032
  instance z031
  connections G {
    z032.o -> z031.i
  }
  connections Hz032 {
    z031.o -> z032.i
  }
}
topology Tz031 {
  instance z031
  instance z030
  connections G {
    z031.o -> z030.i
  }
  connections Hz031 {
    z030.o -> z031.i
  }
}
topology Tz030 {
  instance z030
  instance z029
  connections G {
    z030.o -> z029.i
  }
  connections Hz030 {
    z029.o -> z030.i
  }
}
topology Tz029 {
  instance z029
  instance z028
  connections G {
    z029.o -> z028.i
  }
  connections Hz029 {
    z028.o -> z029.i
  }
}
topology Tz028 {
  instance z028
  instance z027
  connections G {
    z028.o -> z027.i
  }
  connections Hz028 {
    z027.o -> z028.i
  }
}
topology Tz027 {
  instance z027
  instance z026
  connections G {
    z027.o -> z026.i
  }
  connections Hz027 {
    z026.o -> z027.i
  }
}
topology Tz026 {
  instance z026
  instance z025
  connections G {
    z026.o -> z025.i
  }
  connections Hz026 {
    z025.o -> z026.i
  }
}
topology Tz025 {
  instance z025
  instance z024
  connections G {
    z025.o -> z024.i
  }
  connections Hz025 {
    z024.o -> z025.i
  }
}
topology Tz024 {
  instance z024
  instance z023
  connections G {
    z024.o -> z023.i
  }
  connections Hz024 {
    z023.o -> z024.i
  }
}
topology Tz023 {
  instance z023
  instance z022
  connections G {
    z023.o -> z022.i
  }
  connections Hz023 {
    z022.o -> z023.i
  }
}
topology Tz022 {
  instance z022
  instance z021
  connections G {
    z022.o -> z021.i
  }
  connections Hz022 {
    z021.o -> z022.i
  }
}
topology Tz021 {
  instance z021
  instance z020
  connections G {
    z021.o -> z020.i
  }
  connections Hz021 {
    z020.o -> z021.i
  }
}
topology Tz020 {
  instance z020
  instance z019
  connections G {
    z020.o -> z019.i
  }
  connections Hz020 {
    z019.o -> z020.i
  }
}
topology Tz019 {
  instance z019
  instance z018
  connections G {
    z019.o -> z018.i
  }
  connections Hz019 {
    z018.o -> z019.i
  }
}
topology Tz018 {
  instance z018
  instance z017
  connections G {
    z018.o -> z017.i
  }
  connections Hz018 {
    z017.o -> z018.i
  }
}
topology Tz017 {
  instance z017
  instance z016
  connections G {
    z017.o -> z016.i
  }
  connections Hz017 {
    z016.o -> z017.i
  }
}
topology Tz016 {
  instance z016
  instance z015
  connections G {
    z016.o -> z015.i
  }
  connections Hz016 {
    z015.o -> z016.i
  }
}
topology Tz015 {
  instance z015
  instance z014
  connections G {
    z015.o -> z014.i
  }
  connections Hz015 {
    z014.o -> z015.i
  }
}
topology Tz014 {
  instance z014
  instance z013
  connections G {
    z014.o -> z013.i
  }
  connections Hz014 {
    z013.o -> z014.i
  }
}
topology Tz013 {
  instance z013
  instance z012
  connections G {
    z013.o -> z012.i
  }
  connections Hz013 {
    z012.o -> z013.i
  }
}
topology Tz012 {
  instance z012
  instance z011
  connections G {
    z012.o -> z011.i
  }
  connections Hz012 {
    z011.o -> z012.i
  }
}
topology Tz011 {
  instance z011
  instance z010
  connections G {
    z011.o -> z010.i
  }
  connections Hz011 {
    z010.o -> z011.i
  }
}
topology Tz010 {
  instance z010
  instance z009
  connections G {
    z010.o -> z009.i
  }
  connections Hz010 {
    z009.o -> z010.i
  }
}
topology Tz009 {
  instance z009
  instance z008
  connections G {
    z009.o -> z008.i
  }
  connections Hz009 {
    z008.o -> z009.i
  }
}
topology Tz008 {
  instance z008
  instance z007
  connections G {
    z008.o -> z007.i
  }
  connections Hz008 {
    z007.o -> z008.i
  }
}
topology Tz007 {
  instance z007
  instance z006
  connections G {
    z007.o -> z006.i
  }
  connections Hz007 {
    z006.o -> z007.i
  }
}
topology Tz006 {
  instance z006
  instance z005
  connections G {
    z006.o -> z005.i
  }
  connections Hz006 {
    z005.o -> z006.i
  }
}
topology Tz005 {
  instance z005
  instance z004
  connections G {
    z005.o -> z004.i
  }
  connections Hz005 {
    z004.o -> z005.i
  }
}
topology Tz004 {
  instance z004
  instance z003
  connections G {
    z004.o -> z003.i
  }
  connections Hz004 {
    z003.o -> z004.i
  }
}
topology Tz003 {
  instance z003
  instance z002
  connections G {
    z003.o -> z002.i
  }
  connections Hz003 {
    z002.o -> z003.i
  }
}
topology Tz002 {
  instance z002
  instance z001
  connections G {
    z002.o -> z001.i
  }
  connections Hz002 {
    z001.o -> z002.i
  }
}
topology Tz001 {
  instance z001
  instance z033
  connections G {
    z001.o -> z033.i
  }
  connections Hz001 {
    z033.o -> z001.i
  }
}
topology Top {
  import Tz001
  import Tz002
  import Tz003
  import Tz004
  import Tz005
  import Tz006
  import Tz007
  import Tz008
  import Tz009
  import Tz010
  import Tz011
  import Tz012
  import Tz013
  import Tz014
  import Tz015
  import Tz016
  import Tz017
  import Tz018
  import Tz019
  import Tz020
  import Tz021
  import Tz022
  import Tz023
  import Tz024
  import Tz025
  import Tz026
  import Tz027
  import Tz028
  import Tz029
  import Tz030
  import Tz031
  import Tz032
  import Tz033
}
