# valid: struct with these members, enum with these constants, arrays; all used by a component with records, containers, ports
enum E {
  z033
  z032
  z031
  z030
  z029
  z028
  z027
  z026
  z025
  z024
  z023
  z022
  z021
  z020
  z019
  z018
  z017
  z016
  z015
  z014
  z013
  z012
  z011
  z010
  z009
  z008
  z007
  z006
  z005
  z004
  z003
  z002
  z001
}
array A = [3] U8
struct S {
  z033: U32
  z032: F64
  z031: string size 8
  z030: bool
  z029: E
  z028: A
  z027: U32
  z026: F64
  z025: string size 8
  z024: bool
  z023: E
  z022: A
  z021: U32
  z020: F64
  z019: string size 8
  z018: bool
  z017: E
  z016: A
  z015: U32
  z014: F64
  z013: string size 8
  z012: bool
  z011: E
  z010: A
  z009: U32
  z008: F64
  z007: string size 8
  z006: bool
  z005: E
  z004: A
  z003: U32
  z002: F64
  z001: string size 8
}
type Tz033 = U32
type Tz032 = S
type Tz031 = E
type Tz030 = A
type Tz029 = U32
type Tz028 = S
type Tz027 = E
type Tz026 = A
type Tz025 = U32
type Tz024 = S
type Tz023 = E
type Tz022 = A
type Tz021 = U32
type Tz020 = S
type Tz019 = E
type Tz018 = A
type Tz017 = U32
type Tz016 = S
type Tz015 = E
type Tz014 = A
type Tz013 = U32
type Tz012 = S
type Tz011 = E
type Tz010 = A
type Tz009 = U32
type Tz008 = S
type Tz007 = E
type Tz006 = A
type Tz005 = U32
type Tz004 = S
type Tz003 = E
type Tz002 = A
type Tz001 = U32
constant kz033 = { z033 = 0, z032 = 1, z031 = 2, z030 = 3, z029 = 4, z028 = 5, z027 = 6, z026 = 7, z025 = 8, z024 = 9, z023 = 10, z022 = 11, z021 = 12, z020 = 13, z019 = 14, z018 = 15, z017 = 16, z016 = 17, z015 = 18, z014 = 19, z013 = 20, z012 = 21, z011 = 22, z010 = 23, z009 = 24, z008 = 25, z007 = 26, z006 = 27, z005 = 28, z004 = 29, z003 = 30, z002 = 31, z001 = 32 }
constant kz032 = { z033 = 0, z032 = 1, z031 = 2, z030 = 3, z029 = 4, z028 = 5, z027 = 6, z026 = 7, z025 = 8, z024 = 9, z023 = 10, z022 = 11, z021 = 12, z020 = 13, z019 = 14, z018 = 15, z017 = 16, z016 = 17, z015 = 18, z014 = 19, z013 = 20, z012 = 21, z011 = 22, z010 = 23, z009 = 24, z008 = 25, z007 = 26, z006 = 27, z005 = 28, z004 = 29, z003 = 30, z002 = 31, z001 = 32 }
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
  telemetry cz033: Tz033
  event ez033(a: Tz033) severity activity low format "{}"
  sync command kz033(a: Tz033)
  param pz033: Tz033
  telemetry cz032: Tz032
  event ez032(a: Tz032) severity activity low format "{}"
  sync command kz032(a: Tz032)
  param pz032: Tz032
  telemetry cz031: Tz031
  event ez031(a: Tz031) severity activity low format "{}"
  sync command kz031(a: Tz031)
  param pz031: Tz031
  telemetry cz030: Tz030
  event ez030(a: Tz030) severity activity low format "{}"
  sync command kz030(a: Tz030)
  param pz030: Tz030
  telemetry cz029: Tz029
  event ez029(a: Tz029) severity activity low format "{}"
  sync command kz029(a: Tz029)
  param pz029: Tz029
  telemetry cz028: Tz028
  event ez028(a: Tz028) severity activity low format "{}"
  sync command kz028(a: Tz028)
  param pz028: Tz028
  telemetry cz027: Tz027
  event ez027(a: Tz027) severity activity low format "{}"
  sync command kz027(a: Tz027)
  param pz027: Tz027
  telemetry cz026: Tz026
  event ez026(a: Tz026) severity activity low format "{}"
  sync command kz026(a: Tz026)
  param pz026: Tz026
  telemetry cz025: Tz025
  event ez025(a: Tz025) severity activity low format "{}"
  sync command kz025(a: Tz025)
  param pz025: Tz025
  telemetry cz024: Tz024
  event ez024(a: Tz024) severity activity low format "{}"
  sync command kz024(a: Tz024)
  param pz024: Tz024
  telemetry cz023: Tz023
  event ez023(a: Tz023) severity activity low format "{}"
  sync command kz023(a: Tz023)
  param pz023: Tz023
  telemetry cz022: Tz022
  event ez022(a: Tz022) severity activity low format "{}"
  sync command kz022(a: Tz022)
  param pz022: Tz022
  telemetry cz021: Tz021
  event ez021(a: Tz021) severity activity low format "{}"
  sync command kz021(a: Tz021)
  param pz021: Tz021
  telemetry cz020: Tz020
  event ez020(a: Tz020) severity activity low format "{}"
  sync command kz020(a: Tz020)
  param pz020: Tz020
  telemetry cz019: Tz019
  event ez019(a: Tz019) severity activity low format "{}"
  sync command kz019(a: Tz019)
  param pz019: Tz019
  telemetry cz018: Tz018
  event ez018(a: Tz018) severity activity low format "{}"
  sync command kz018(a: Tz018)
  param pz018: Tz018
  telemetry cz017: Tz017
  event ez017(a: Tz017) severity activity low format "{}"
  sync command kz017(a: Tz017)
  param pz017: Tz017
  telemetry cz016: Tz016
  event ez016(a: Tz016) severity activity low format "{}"
  sync command kz016(a: Tz016)
  param pz016: Tz016
  telemetry cz015: Tz015
  event ez015(a: Tz015) severity activity low format "{}"
  sync command kz015(a: Tz015)
  param pz015: Tz015
  telemetry cz014: Tz014
  event ez014(a: Tz014) severity activity low format "{}"
  sync command kz014(a: Tz014)
  param pz014: Tz014
  telemetry cz013: Tz013
  event ez013(a: Tz013) severity activity low format "{}"
  sync command kz013(a: Tz013)
  param pz013: Tz013
  telemetry cz012: Tz012
  event ez012(a: Tz012) severity activity low format "{}"
  sync command kz012(a: Tz012)
  param pz012: Tz012
  telemetry cz011: Tz011
  event ez011(a: Tz011) severity activity low format "{}"
  sync command kz011(a: Tz011)
  param pz011: Tz011
  telemetry cz010: Tz010
  event ez010(a: Tz010) severity activity low format "{}"
  sync command kz010(a: Tz010)
  param pz010: Tz010
  telemetry cz009: Tz009
  event ez009(a: Tz009) severity activity low format "{}"
  sync command kz009(a: Tz009)
  param pz009: Tz009
  telemetry cz008: Tz008
  event ez008(a: Tz008) severity activity low format "{}"
  sync command kz008(a: Tz008)
  param pz008: Tz008
  telemetry cz007: Tz007
  event ez007(a: Tz007) severity activity low format "{}"
  sync command kz007(a: Tz007)
  param pz007: Tz007
  telemetry cz006: Tz006
  event ez006(a: Tz006) severity activity low format "{}"
  sync command kz006(a: Tz006)
  param pz006: Tz006
  telemetry cz005: Tz005
  event ez005(a: Tz005) severity activity low format "{}"
  sync command kz005(a: Tz005)
  param pz005: Tz005
  telemetry cz004: Tz004
  event ez004(a: Tz004) severity activity low format "{}"
  sync command kz004(a: Tz004)
  param pz004: Tz004
  telemetry cz003: Tz003
  event ez003(a: Tz003) severity activity low format "{}"
  sync command kz003(a: Tz003)
  param pz003: Tz003
  telemetry cz002: Tz002
  event ez002(a: Tz002) severity activity low format "{}"
  sync command kz002(a: Tz002)
  param pz002: Tz002
  telemetry cz001: Tz001
  event ez001(a: Tz001) severity activity low format "{}"
  sync command kz001(a: Tz001)
  param pz001: Tz001
  product get port productGetOut
  product send port productSendOut
  product record rz033: Tz033
  product container dz033
  product record rz032: Tz032
  product container dz032
  product record rz031: Tz031
  product container dz031
  product record rz030: Tz030
  product container dz030
  product record rz029: Tz029
  product container dz029
  product record rz028: Tz028
  product container dz028
  product record rz027: Tz027
  product container dz027
  product record rz026: Tz026
  product container dz026
  product record rz025: Tz025
  product container dz025
  product record rz024: Tz024
  product container dz024
  product record rz023: Tz023
  product container dz023
  product record rz022: Tz022
  product container dz022
  product record rz021: Tz021
  product container dz021
  product record rz020: Tz020
  product container dz020
  product record rz019: Tz019
  product container dz019
  product record rz018: Tz018
  product container dz018
  product record rz017: Tz017
  product container dz017
  product record rz016: Tz016
  product container dz016
  product record rz015: Tz015
  product container dz015
  product record rz014: Tz014
  product container dz014
  product record rz013: Tz013
  product container dz013
  product record rz012: Tz012
  product container dz012
  product record rz011: Tz011
  product container dz011
  product record rz010: Tz010
  product container dz010
  product record rz009: Tz009
  product container dz009
  product record rz008: Tz008
  product container dz008
  product record rz007: Tz007
  product container dz007
  product record rz006: Tz006
  product container dz006
  product record rz005: Tz005
  product container dz005
  product record rz004: Tz004
  product container dz004
  product record rz003: Tz003
  product container dz003
  product record rz002: Tz002
  product container dz002
  product record rz001: Tz001
  product container dz001
}
instance c: C base id 0x100
deployment topology T {
  instance c
  telemetry packets Pk {
    packet P0 id 0 group 0 {
      c.cz001
      c.cz002
      c.cz003
      c.cz004
      c.cz005
      c.cz006
      c.cz007
      c.cz008
      c.cz009
      c.cz010
      c.cz011
      c.cz012
      c.cz013
      c.cz014
      c.cz015
      c.cz016
      c.cz017
      c.cz018
      c.cz019
      c.cz020
      c.cz021
      c.cz022
      c.cz023
      c.cz024
      c.cz025
      c.cz026
      c.cz027
      c.cz028
      c.cz029
      c.cz030
      c.cz031
      c.cz032
      c.cz033
    }
  }
}
