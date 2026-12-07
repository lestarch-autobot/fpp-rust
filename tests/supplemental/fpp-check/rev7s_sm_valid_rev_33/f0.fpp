# valid: states, signals, actions, guards and choices with these names; used by a component
state machine M {
  action az033
  action az032
  action az031
  action az030
  action az029
  action az028
  action az027
  action az026
  action az025
  action az024
  action az023
  action az022
  action az021
  action az020
  action az019
  action az018
  action az017
  action az016
  action az015
  action az014
  action az013
  action az012
  action az011
  action az010
  action az009
  action az008
  action az007
  action az006
  action az005
  action az004
  action az003
  action az002
  action az001
  guard gz033
  guard gz032
  guard gz031
  guard gz030
  guard gz029
  guard gz028
  guard gz027
  guard gz026
  guard gz025
  guard gz024
  guard gz023
  guard gz022
  guard gz021
  guard gz020
  guard gz019
  guard gz018
  guard gz017
  guard gz016
  guard gz015
  guard gz014
  guard gz013
  guard gz012
  guard gz011
  guard gz010
  guard gz009
  guard gz008
  guard gz007
  guard gz006
  guard gz005
  guard gz004
  guard gz003
  guard gz002
  guard gz001
  signal sz033
  signal sz032
  signal sz031
  signal sz030
  signal sz029
  signal sz028
  signal sz027
  signal sz026
  signal sz025
  signal sz024
  signal sz023
  signal sz022
  signal sz021
  signal sz020
  signal sz019
  signal sz018
  signal sz017
  signal sz016
  signal sz015
  signal sz014
  signal sz013
  signal sz012
  signal sz011
  signal sz010
  signal sz009
  signal sz008
  signal sz007
  signal sz006
  signal sz005
  signal sz004
  signal sz003
  signal sz002
  signal sz001
  initial do { az033, az032, az031, az030, az029 } enter tz033
  choice cz033 { if gz033 do { az033 } enter tz032 else enter tz033 }
  choice cz032 { if gz032 do { az032 } enter tz031 else enter tz033 }
  choice cz031 { if gz031 do { az031 } enter tz030 else enter tz033 }
  choice cz030 { if gz030 do { az030 } enter tz029 else enter tz033 }
  choice cz029 { if gz029 do { az029 } enter tz028 else enter tz033 }
  choice cz028 { if gz028 do { az028 } enter tz027 else enter tz033 }
  choice cz027 { if gz027 do { az027 } enter tz026 else enter tz033 }
  choice cz026 { if gz026 do { az026 } enter tz025 else enter tz033 }
  choice cz025 { if gz025 do { az025 } enter tz024 else enter tz033 }
  choice cz024 { if gz024 do { az024 } enter tz023 else enter tz033 }
  choice cz023 { if gz023 do { az023 } enter tz022 else enter tz033 }
  choice cz022 { if gz022 do { az022 } enter tz021 else enter tz033 }
  choice cz021 { if gz021 do { az021 } enter tz020 else enter tz033 }
  choice cz020 { if gz020 do { az020 } enter tz019 else enter tz033 }
  choice cz019 { if gz019 do { az019 } enter tz018 else enter tz033 }
  choice cz018 { if gz018 do { az018 } enter tz017 else enter tz033 }
  choice cz017 { if gz017 do { az017 } enter tz016 else enter tz033 }
  choice cz016 { if gz016 do { az016 } enter tz015 else enter tz033 }
  choice cz015 { if gz015 do { az015 } enter tz014 else enter tz033 }
  choice cz014 { if gz014 do { az014 } enter tz013 else enter tz033 }
  choice cz013 { if gz013 do { az013 } enter tz012 else enter tz033 }
  choice cz012 { if gz012 do { az012 } enter tz011 else enter tz033 }
  choice cz011 { if gz011 do { az011 } enter tz010 else enter tz033 }
  choice cz010 { if gz010 do { az010 } enter tz009 else enter tz033 }
  choice cz009 { if gz009 do { az009 } enter tz008 else enter tz033 }
  choice cz008 { if gz008 do { az008 } enter tz007 else enter tz033 }
  choice cz007 { if gz007 do { az007 } enter tz006 else enter tz033 }
  choice cz006 { if gz006 do { az006 } enter tz005 else enter tz033 }
  choice cz005 { if gz005 do { az005 } enter tz004 else enter tz033 }
  choice cz004 { if gz004 do { az004 } enter tz003 else enter tz033 }
  choice cz003 { if gz003 do { az003 } enter tz002 else enter tz033 }
  choice cz002 { if gz002 do { az002 } enter tz001 else enter tz033 }
  choice cz001 { if gz001 do { az001 } enter tz033 else enter tz033 }
  state tz033 {
    entry do { az033 }
    on sz033 enter cz033
    on sz032 if gz032 do { az032, az033 } enter tz032
    on sz031 if gz031 do { az031, az033 } enter tz031
    on sz030 if gz030 do { az030, az033 } enter tz030
    on sz029 if gz029 do { az029, az033 } enter tz029
    on sz028 if gz028 do { az028, az033 } enter tz028
    on sz027 if gz027 do { az027, az033 } enter tz027
    on sz026 if gz026 do { az026, az033 } enter tz026
    on sz025 if gz025 do { az025, az033 } enter tz025
    on sz024 if gz024 do { az024, az033 } enter tz024
    on sz023 if gz023 do { az023, az033 } enter tz023
    on sz022 if gz022 do { az022, az033 } enter tz022
    on sz021 if gz021 do { az021, az033 } enter tz021
    on sz020 if gz020 do { az020, az033 } enter tz020
    on sz019 if gz019 do { az019, az033 } enter tz019
    on sz018 if gz018 do { az018, az033 } enter tz018
    on sz017 if gz017 do { az017, az033 } enter tz017
    on sz016 if gz016 do { az016, az033 } enter tz016
    on sz015 if gz015 do { az015, az033 } enter tz015
    on sz014 if gz014 do { az014, az033 } enter tz014
    on sz013 if gz013 do { az013, az033 } enter tz013
    on sz012 if gz012 do { az012, az033 } enter tz012
    on sz011 if gz011 do { az011, az033 } enter tz011
    on sz010 if gz010 do { az010, az033 } enter tz010
    on sz009 if gz009 do { az009, az033 } enter tz009
    on sz008 if gz008 do { az008, az033 } enter tz008
    on sz007 if gz007 do { az007, az033 } enter tz007
    on sz006 if gz006 do { az006, az033 } enter tz006
    on sz005 if gz005 do { az005, az033 } enter tz005
    on sz004 if gz004 do { az004, az033 } enter tz004
    on sz003 if gz003 do { az003, az033 } enter tz003
    on sz002 if gz002 do { az002, az033 } enter tz002
    on sz001 if gz001 do { az001, az033 } enter tz001
  }
  state tz032 {
    entry do { az032 }
    on sz033 enter cz032
    on sz032 if gz032 do { az032, az032 } enter tz032
    on sz031 if gz031 do { az031, az032 } enter tz031
    on sz030 if gz030 do { az030, az032 } enter tz030
    on sz029 if gz029 do { az029, az032 } enter tz029
    on sz028 if gz028 do { az028, az032 } enter tz028
    on sz027 if gz027 do { az027, az032 } enter tz027
    on sz026 if gz026 do { az026, az032 } enter tz026
    on sz025 if gz025 do { az025, az032 } enter tz025
    on sz024 if gz024 do { az024, az032 } enter tz024
    on sz023 if gz023 do { az023, az032 } enter tz023
    on sz022 if gz022 do { az022, az032 } enter tz022
    on sz021 if gz021 do { az021, az032 } enter tz021
    on sz020 if gz020 do { az020, az032 } enter tz020
    on sz019 if gz019 do { az019, az032 } enter tz019
    on sz018 if gz018 do { az018, az032 } enter tz018
    on sz017 if gz017 do { az017, az032 } enter tz017
    on sz016 if gz016 do { az016, az032 } enter tz016
    on sz015 if gz015 do { az015, az032 } enter tz015
    on sz014 if gz014 do { az014, az032 } enter tz014
    on sz013 if gz013 do { az013, az032 } enter tz013
    on sz012 if gz012 do { az012, az032 } enter tz012
    on sz011 if gz011 do { az011, az032 } enter tz011
    on sz010 if gz010 do { az010, az032 } enter tz010
    on sz009 if gz009 do { az009, az032 } enter tz009
    on sz008 if gz008 do { az008, az032 } enter tz008
    on sz007 if gz007 do { az007, az032 } enter tz007
    on sz006 if gz006 do { az006, az032 } enter tz006
    on sz005 if gz005 do { az005, az032 } enter tz005
    on sz004 if gz004 do { az004, az032 } enter tz004
    on sz003 if gz003 do { az003, az032 } enter tz003
    on sz002 if gz002 do { az002, az032 } enter tz002
    on sz001 if gz001 do { az001, az032 } enter tz001
  }
  state tz031 {
    entry do { az031 }
    on sz033 enter cz031
    on sz032 if gz032 do { az032, az031 } enter tz032
    on sz031 if gz031 do { az031, az031 } enter tz031
    on sz030 if gz030 do { az030, az031 } enter tz030
    on sz029 if gz029 do { az029, az031 } enter tz029
    on sz028 if gz028 do { az028, az031 } enter tz028
    on sz027 if gz027 do { az027, az031 } enter tz027
    on sz026 if gz026 do { az026, az031 } enter tz026
    on sz025 if gz025 do { az025, az031 } enter tz025
    on sz024 if gz024 do { az024, az031 } enter tz024
    on sz023 if gz023 do { az023, az031 } enter tz023
    on sz022 if gz022 do { az022, az031 } enter tz022
    on sz021 if gz021 do { az021, az031 } enter tz021
    on sz020 if gz020 do { az020, az031 } enter tz020
    on sz019 if gz019 do { az019, az031 } enter tz019
    on sz018 if gz018 do { az018, az031 } enter tz018
    on sz017 if gz017 do { az017, az031 } enter tz017
    on sz016 if gz016 do { az016, az031 } enter tz016
    on sz015 if gz015 do { az015, az031 } enter tz015
    on sz014 if gz014 do { az014, az031 } enter tz014
    on sz013 if gz013 do { az013, az031 } enter tz013
    on sz012 if gz012 do { az012, az031 } enter tz012
    on sz011 if gz011 do { az011, az031 } enter tz011
    on sz010 if gz010 do { az010, az031 } enter tz010
    on sz009 if gz009 do { az009, az031 } enter tz009
    on sz008 if gz008 do { az008, az031 } enter tz008
    on sz007 if gz007 do { az007, az031 } enter tz007
    on sz006 if gz006 do { az006, az031 } enter tz006
    on sz005 if gz005 do { az005, az031 } enter tz005
    on sz004 if gz004 do { az004, az031 } enter tz004
    on sz003 if gz003 do { az003, az031 } enter tz003
    on sz002 if gz002 do { az002, az031 } enter tz002
    on sz001 if gz001 do { az001, az031 } enter tz001
  }
  state tz030 {
    entry do { az030 }
    on sz033 enter cz030
    on sz032 if gz032 do { az032, az030 } enter tz032
    on sz031 if gz031 do { az031, az030 } enter tz031
    on sz030 if gz030 do { az030, az030 } enter tz030
    on sz029 if gz029 do { az029, az030 } enter tz029
    on sz028 if gz028 do { az028, az030 } enter tz028
    on sz027 if gz027 do { az027, az030 } enter tz027
    on sz026 if gz026 do { az026, az030 } enter tz026
    on sz025 if gz025 do { az025, az030 } enter tz025
    on sz024 if gz024 do { az024, az030 } enter tz024
    on sz023 if gz023 do { az023, az030 } enter tz023
    on sz022 if gz022 do { az022, az030 } enter tz022
    on sz021 if gz021 do { az021, az030 } enter tz021
    on sz020 if gz020 do { az020, az030 } enter tz020
    on sz019 if gz019 do { az019, az030 } enter tz019
    on sz018 if gz018 do { az018, az030 } enter tz018
    on sz017 if gz017 do { az017, az030 } enter tz017
    on sz016 if gz016 do { az016, az030 } enter tz016
    on sz015 if gz015 do { az015, az030 } enter tz015
    on sz014 if gz014 do { az014, az030 } enter tz014
    on sz013 if gz013 do { az013, az030 } enter tz013
    on sz012 if gz012 do { az012, az030 } enter tz012
    on sz011 if gz011 do { az011, az030 } enter tz011
    on sz010 if gz010 do { az010, az030 } enter tz010
    on sz009 if gz009 do { az009, az030 } enter tz009
    on sz008 if gz008 do { az008, az030 } enter tz008
    on sz007 if gz007 do { az007, az030 } enter tz007
    on sz006 if gz006 do { az006, az030 } enter tz006
    on sz005 if gz005 do { az005, az030 } enter tz005
    on sz004 if gz004 do { az004, az030 } enter tz004
    on sz003 if gz003 do { az003, az030 } enter tz003
    on sz002 if gz002 do { az002, az030 } enter tz002
    on sz001 if gz001 do { az001, az030 } enter tz001
  }
  state tz029 {
    entry do { az029 }
    on sz033 enter cz029
    on sz032 if gz032 do { az032, az029 } enter tz032
    on sz031 if gz031 do { az031, az029 } enter tz031
    on sz030 if gz030 do { az030, az029 } enter tz030
    on sz029 if gz029 do { az029, az029 } enter tz029
    on sz028 if gz028 do { az028, az029 } enter tz028
    on sz027 if gz027 do { az027, az029 } enter tz027
    on sz026 if gz026 do { az026, az029 } enter tz026
    on sz025 if gz025 do { az025, az029 } enter tz025
    on sz024 if gz024 do { az024, az029 } enter tz024
    on sz023 if gz023 do { az023, az029 } enter tz023
    on sz022 if gz022 do { az022, az029 } enter tz022
    on sz021 if gz021 do { az021, az029 } enter tz021
    on sz020 if gz020 do { az020, az029 } enter tz020
    on sz019 if gz019 do { az019, az029 } enter tz019
    on sz018 if gz018 do { az018, az029 } enter tz018
    on sz017 if gz017 do { az017, az029 } enter tz017
    on sz016 if gz016 do { az016, az029 } enter tz016
    on sz015 if gz015 do { az015, az029 } enter tz015
    on sz014 if gz014 do { az014, az029 } enter tz014
    on sz013 if gz013 do { az013, az029 } enter tz013
    on sz012 if gz012 do { az012, az029 } enter tz012
    on sz011 if gz011 do { az011, az029 } enter tz011
    on sz010 if gz010 do { az010, az029 } enter tz010
    on sz009 if gz009 do { az009, az029 } enter tz009
    on sz008 if gz008 do { az008, az029 } enter tz008
    on sz007 if gz007 do { az007, az029 } enter tz007
    on sz006 if gz006 do { az006, az029 } enter tz006
    on sz005 if gz005 do { az005, az029 } enter tz005
    on sz004 if gz004 do { az004, az029 } enter tz004
    on sz003 if gz003 do { az003, az029 } enter tz003
    on sz002 if gz002 do { az002, az029 } enter tz002
    on sz001 if gz001 do { az001, az029 } enter tz001
  }
  state tz028 {
    entry do { az028 }
    on sz033 enter cz028
    on sz032 if gz032 do { az032, az028 } enter tz032
    on sz031 if gz031 do { az031, az028 } enter tz031
    on sz030 if gz030 do { az030, az028 } enter tz030
    on sz029 if gz029 do { az029, az028 } enter tz029
    on sz028 if gz028 do { az028, az028 } enter tz028
    on sz027 if gz027 do { az027, az028 } enter tz027
    on sz026 if gz026 do { az026, az028 } enter tz026
    on sz025 if gz025 do { az025, az028 } enter tz025
    on sz024 if gz024 do { az024, az028 } enter tz024
    on sz023 if gz023 do { az023, az028 } enter tz023
    on sz022 if gz022 do { az022, az028 } enter tz022
    on sz021 if gz021 do { az021, az028 } enter tz021
    on sz020 if gz020 do { az020, az028 } enter tz020
    on sz019 if gz019 do { az019, az028 } enter tz019
    on sz018 if gz018 do { az018, az028 } enter tz018
    on sz017 if gz017 do { az017, az028 } enter tz017
    on sz016 if gz016 do { az016, az028 } enter tz016
    on sz015 if gz015 do { az015, az028 } enter tz015
    on sz014 if gz014 do { az014, az028 } enter tz014
    on sz013 if gz013 do { az013, az028 } enter tz013
    on sz012 if gz012 do { az012, az028 } enter tz012
    on sz011 if gz011 do { az011, az028 } enter tz011
    on sz010 if gz010 do { az010, az028 } enter tz010
    on sz009 if gz009 do { az009, az028 } enter tz009
    on sz008 if gz008 do { az008, az028 } enter tz008
    on sz007 if gz007 do { az007, az028 } enter tz007
    on sz006 if gz006 do { az006, az028 } enter tz006
    on sz005 if gz005 do { az005, az028 } enter tz005
    on sz004 if gz004 do { az004, az028 } enter tz004
    on sz003 if gz003 do { az003, az028 } enter tz003
    on sz002 if gz002 do { az002, az028 } enter tz002
    on sz001 if gz001 do { az001, az028 } enter tz001
  }
  state tz027 {
    entry do { az027 }
    on sz033 enter cz027
    on sz032 if gz032 do { az032, az027 } enter tz032
    on sz031 if gz031 do { az031, az027 } enter tz031
    on sz030 if gz030 do { az030, az027 } enter tz030
    on sz029 if gz029 do { az029, az027 } enter tz029
    on sz028 if gz028 do { az028, az027 } enter tz028
    on sz027 if gz027 do { az027, az027 } enter tz027
    on sz026 if gz026 do { az026, az027 } enter tz026
    on sz025 if gz025 do { az025, az027 } enter tz025
    on sz024 if gz024 do { az024, az027 } enter tz024
    on sz023 if gz023 do { az023, az027 } enter tz023
    on sz022 if gz022 do { az022, az027 } enter tz022
    on sz021 if gz021 do { az021, az027 } enter tz021
    on sz020 if gz020 do { az020, az027 } enter tz020
    on sz019 if gz019 do { az019, az027 } enter tz019
    on sz018 if gz018 do { az018, az027 } enter tz018
    on sz017 if gz017 do { az017, az027 } enter tz017
    on sz016 if gz016 do { az016, az027 } enter tz016
    on sz015 if gz015 do { az015, az027 } enter tz015
    on sz014 if gz014 do { az014, az027 } enter tz014
    on sz013 if gz013 do { az013, az027 } enter tz013
    on sz012 if gz012 do { az012, az027 } enter tz012
    on sz011 if gz011 do { az011, az027 } enter tz011
    on sz010 if gz010 do { az010, az027 } enter tz010
    on sz009 if gz009 do { az009, az027 } enter tz009
    on sz008 if gz008 do { az008, az027 } enter tz008
    on sz007 if gz007 do { az007, az027 } enter tz007
    on sz006 if gz006 do { az006, az027 } enter tz006
    on sz005 if gz005 do { az005, az027 } enter tz005
    on sz004 if gz004 do { az004, az027 } enter tz004
    on sz003 if gz003 do { az003, az027 } enter tz003
    on sz002 if gz002 do { az002, az027 } enter tz002
    on sz001 if gz001 do { az001, az027 } enter tz001
  }
  state tz026 {
    entry do { az026 }
    on sz033 enter cz026
    on sz032 if gz032 do { az032, az026 } enter tz032
    on sz031 if gz031 do { az031, az026 } enter tz031
    on sz030 if gz030 do { az030, az026 } enter tz030
    on sz029 if gz029 do { az029, az026 } enter tz029
    on sz028 if gz028 do { az028, az026 } enter tz028
    on sz027 if gz027 do { az027, az026 } enter tz027
    on sz026 if gz026 do { az026, az026 } enter tz026
    on sz025 if gz025 do { az025, az026 } enter tz025
    on sz024 if gz024 do { az024, az026 } enter tz024
    on sz023 if gz023 do { az023, az026 } enter tz023
    on sz022 if gz022 do { az022, az026 } enter tz022
    on sz021 if gz021 do { az021, az026 } enter tz021
    on sz020 if gz020 do { az020, az026 } enter tz020
    on sz019 if gz019 do { az019, az026 } enter tz019
    on sz018 if gz018 do { az018, az026 } enter tz018
    on sz017 if gz017 do { az017, az026 } enter tz017
    on sz016 if gz016 do { az016, az026 } enter tz016
    on sz015 if gz015 do { az015, az026 } enter tz015
    on sz014 if gz014 do { az014, az026 } enter tz014
    on sz013 if gz013 do { az013, az026 } enter tz013
    on sz012 if gz012 do { az012, az026 } enter tz012
    on sz011 if gz011 do { az011, az026 } enter tz011
    on sz010 if gz010 do { az010, az026 } enter tz010
    on sz009 if gz009 do { az009, az026 } enter tz009
    on sz008 if gz008 do { az008, az026 } enter tz008
    on sz007 if gz007 do { az007, az026 } enter tz007
    on sz006 if gz006 do { az006, az026 } enter tz006
    on sz005 if gz005 do { az005, az026 } enter tz005
    on sz004 if gz004 do { az004, az026 } enter tz004
    on sz003 if gz003 do { az003, az026 } enter tz003
    on sz002 if gz002 do { az002, az026 } enter tz002
    on sz001 if gz001 do { az001, az026 } enter tz001
  }
  state tz025 {
    entry do { az025 }
    on sz033 enter cz025
    on sz032 if gz032 do { az032, az025 } enter tz032
    on sz031 if gz031 do { az031, az025 } enter tz031
    on sz030 if gz030 do { az030, az025 } enter tz030
    on sz029 if gz029 do { az029, az025 } enter tz029
    on sz028 if gz028 do { az028, az025 } enter tz028
    on sz027 if gz027 do { az027, az025 } enter tz027
    on sz026 if gz026 do { az026, az025 } enter tz026
    on sz025 if gz025 do { az025, az025 } enter tz025
    on sz024 if gz024 do { az024, az025 } enter tz024
    on sz023 if gz023 do { az023, az025 } enter tz023
    on sz022 if gz022 do { az022, az025 } enter tz022
    on sz021 if gz021 do { az021, az025 } enter tz021
    on sz020 if gz020 do { az020, az025 } enter tz020
    on sz019 if gz019 do { az019, az025 } enter tz019
    on sz018 if gz018 do { az018, az025 } enter tz018
    on sz017 if gz017 do { az017, az025 } enter tz017
    on sz016 if gz016 do { az016, az025 } enter tz016
    on sz015 if gz015 do { az015, az025 } enter tz015
    on sz014 if gz014 do { az014, az025 } enter tz014
    on sz013 if gz013 do { az013, az025 } enter tz013
    on sz012 if gz012 do { az012, az025 } enter tz012
    on sz011 if gz011 do { az011, az025 } enter tz011
    on sz010 if gz010 do { az010, az025 } enter tz010
    on sz009 if gz009 do { az009, az025 } enter tz009
    on sz008 if gz008 do { az008, az025 } enter tz008
    on sz007 if gz007 do { az007, az025 } enter tz007
    on sz006 if gz006 do { az006, az025 } enter tz006
    on sz005 if gz005 do { az005, az025 } enter tz005
    on sz004 if gz004 do { az004, az025 } enter tz004
    on sz003 if gz003 do { az003, az025 } enter tz003
    on sz002 if gz002 do { az002, az025 } enter tz002
    on sz001 if gz001 do { az001, az025 } enter tz001
  }
  state tz024 {
    entry do { az024 }
    on sz033 enter cz024
    on sz032 if gz032 do { az032, az024 } enter tz032
    on sz031 if gz031 do { az031, az024 } enter tz031
    on sz030 if gz030 do { az030, az024 } enter tz030
    on sz029 if gz029 do { az029, az024 } enter tz029
    on sz028 if gz028 do { az028, az024 } enter tz028
    on sz027 if gz027 do { az027, az024 } enter tz027
    on sz026 if gz026 do { az026, az024 } enter tz026
    on sz025 if gz025 do { az025, az024 } enter tz025
    on sz024 if gz024 do { az024, az024 } enter tz024
    on sz023 if gz023 do { az023, az024 } enter tz023
    on sz022 if gz022 do { az022, az024 } enter tz022
    on sz021 if gz021 do { az021, az024 } enter tz021
    on sz020 if gz020 do { az020, az024 } enter tz020
    on sz019 if gz019 do { az019, az024 } enter tz019
    on sz018 if gz018 do { az018, az024 } enter tz018
    on sz017 if gz017 do { az017, az024 } enter tz017
    on sz016 if gz016 do { az016, az024 } enter tz016
    on sz015 if gz015 do { az015, az024 } enter tz015
    on sz014 if gz014 do { az014, az024 } enter tz014
    on sz013 if gz013 do { az013, az024 } enter tz013
    on sz012 if gz012 do { az012, az024 } enter tz012
    on sz011 if gz011 do { az011, az024 } enter tz011
    on sz010 if gz010 do { az010, az024 } enter tz010
    on sz009 if gz009 do { az009, az024 } enter tz009
    on sz008 if gz008 do { az008, az024 } enter tz008
    on sz007 if gz007 do { az007, az024 } enter tz007
    on sz006 if gz006 do { az006, az024 } enter tz006
    on sz005 if gz005 do { az005, az024 } enter tz005
    on sz004 if gz004 do { az004, az024 } enter tz004
    on sz003 if gz003 do { az003, az024 } enter tz003
    on sz002 if gz002 do { az002, az024 } enter tz002
    on sz001 if gz001 do { az001, az024 } enter tz001
  }
  state tz023 {
    entry do { az023 }
    on sz033 enter cz023
    on sz032 if gz032 do { az032, az023 } enter tz032
    on sz031 if gz031 do { az031, az023 } enter tz031
    on sz030 if gz030 do { az030, az023 } enter tz030
    on sz029 if gz029 do { az029, az023 } enter tz029
    on sz028 if gz028 do { az028, az023 } enter tz028
    on sz027 if gz027 do { az027, az023 } enter tz027
    on sz026 if gz026 do { az026, az023 } enter tz026
    on sz025 if gz025 do { az025, az023 } enter tz025
    on sz024 if gz024 do { az024, az023 } enter tz024
    on sz023 if gz023 do { az023, az023 } enter tz023
    on sz022 if gz022 do { az022, az023 } enter tz022
    on sz021 if gz021 do { az021, az023 } enter tz021
    on sz020 if gz020 do { az020, az023 } enter tz020
    on sz019 if gz019 do { az019, az023 } enter tz019
    on sz018 if gz018 do { az018, az023 } enter tz018
    on sz017 if gz017 do { az017, az023 } enter tz017
    on sz016 if gz016 do { az016, az023 } enter tz016
    on sz015 if gz015 do { az015, az023 } enter tz015
    on sz014 if gz014 do { az014, az023 } enter tz014
    on sz013 if gz013 do { az013, az023 } enter tz013
    on sz012 if gz012 do { az012, az023 } enter tz012
    on sz011 if gz011 do { az011, az023 } enter tz011
    on sz010 if gz010 do { az010, az023 } enter tz010
    on sz009 if gz009 do { az009, az023 } enter tz009
    on sz008 if gz008 do { az008, az023 } enter tz008
    on sz007 if gz007 do { az007, az023 } enter tz007
    on sz006 if gz006 do { az006, az023 } enter tz006
    on sz005 if gz005 do { az005, az023 } enter tz005
    on sz004 if gz004 do { az004, az023 } enter tz004
    on sz003 if gz003 do { az003, az023 } enter tz003
    on sz002 if gz002 do { az002, az023 } enter tz002
    on sz001 if gz001 do { az001, az023 } enter tz001
  }
  state tz022 {
    entry do { az022 }
    on sz033 enter cz022
    on sz032 if gz032 do { az032, az022 } enter tz032
    on sz031 if gz031 do { az031, az022 } enter tz031
    on sz030 if gz030 do { az030, az022 } enter tz030
    on sz029 if gz029 do { az029, az022 } enter tz029
    on sz028 if gz028 do { az028, az022 } enter tz028
    on sz027 if gz027 do { az027, az022 } enter tz027
    on sz026 if gz026 do { az026, az022 } enter tz026
    on sz025 if gz025 do { az025, az022 } enter tz025
    on sz024 if gz024 do { az024, az022 } enter tz024
    on sz023 if gz023 do { az023, az022 } enter tz023
    on sz022 if gz022 do { az022, az022 } enter tz022
    on sz021 if gz021 do { az021, az022 } enter tz021
    on sz020 if gz020 do { az020, az022 } enter tz020
    on sz019 if gz019 do { az019, az022 } enter tz019
    on sz018 if gz018 do { az018, az022 } enter tz018
    on sz017 if gz017 do { az017, az022 } enter tz017
    on sz016 if gz016 do { az016, az022 } enter tz016
    on sz015 if gz015 do { az015, az022 } enter tz015
    on sz014 if gz014 do { az014, az022 } enter tz014
    on sz013 if gz013 do { az013, az022 } enter tz013
    on sz012 if gz012 do { az012, az022 } enter tz012
    on sz011 if gz011 do { az011, az022 } enter tz011
    on sz010 if gz010 do { az010, az022 } enter tz010
    on sz009 if gz009 do { az009, az022 } enter tz009
    on sz008 if gz008 do { az008, az022 } enter tz008
    on sz007 if gz007 do { az007, az022 } enter tz007
    on sz006 if gz006 do { az006, az022 } enter tz006
    on sz005 if gz005 do { az005, az022 } enter tz005
    on sz004 if gz004 do { az004, az022 } enter tz004
    on sz003 if gz003 do { az003, az022 } enter tz003
    on sz002 if gz002 do { az002, az022 } enter tz002
    on sz001 if gz001 do { az001, az022 } enter tz001
  }
  state tz021 {
    entry do { az021 }
    on sz033 enter cz021
    on sz032 if gz032 do { az032, az021 } enter tz032
    on sz031 if gz031 do { az031, az021 } enter tz031
    on sz030 if gz030 do { az030, az021 } enter tz030
    on sz029 if gz029 do { az029, az021 } enter tz029
    on sz028 if gz028 do { az028, az021 } enter tz028
    on sz027 if gz027 do { az027, az021 } enter tz027
    on sz026 if gz026 do { az026, az021 } enter tz026
    on sz025 if gz025 do { az025, az021 } enter tz025
    on sz024 if gz024 do { az024, az021 } enter tz024
    on sz023 if gz023 do { az023, az021 } enter tz023
    on sz022 if gz022 do { az022, az021 } enter tz022
    on sz021 if gz021 do { az021, az021 } enter tz021
    on sz020 if gz020 do { az020, az021 } enter tz020
    on sz019 if gz019 do { az019, az021 } enter tz019
    on sz018 if gz018 do { az018, az021 } enter tz018
    on sz017 if gz017 do { az017, az021 } enter tz017
    on sz016 if gz016 do { az016, az021 } enter tz016
    on sz015 if gz015 do { az015, az021 } enter tz015
    on sz014 if gz014 do { az014, az021 } enter tz014
    on sz013 if gz013 do { az013, az021 } enter tz013
    on sz012 if gz012 do { az012, az021 } enter tz012
    on sz011 if gz011 do { az011, az021 } enter tz011
    on sz010 if gz010 do { az010, az021 } enter tz010
    on sz009 if gz009 do { az009, az021 } enter tz009
    on sz008 if gz008 do { az008, az021 } enter tz008
    on sz007 if gz007 do { az007, az021 } enter tz007
    on sz006 if gz006 do { az006, az021 } enter tz006
    on sz005 if gz005 do { az005, az021 } enter tz005
    on sz004 if gz004 do { az004, az021 } enter tz004
    on sz003 if gz003 do { az003, az021 } enter tz003
    on sz002 if gz002 do { az002, az021 } enter tz002
    on sz001 if gz001 do { az001, az021 } enter tz001
  }
  state tz020 {
    entry do { az020 }
    on sz033 enter cz020
    on sz032 if gz032 do { az032, az020 } enter tz032
    on sz031 if gz031 do { az031, az020 } enter tz031
    on sz030 if gz030 do { az030, az020 } enter tz030
    on sz029 if gz029 do { az029, az020 } enter tz029
    on sz028 if gz028 do { az028, az020 } enter tz028
    on sz027 if gz027 do { az027, az020 } enter tz027
    on sz026 if gz026 do { az026, az020 } enter tz026
    on sz025 if gz025 do { az025, az020 } enter tz025
    on sz024 if gz024 do { az024, az020 } enter tz024
    on sz023 if gz023 do { az023, az020 } enter tz023
    on sz022 if gz022 do { az022, az020 } enter tz022
    on sz021 if gz021 do { az021, az020 } enter tz021
    on sz020 if gz020 do { az020, az020 } enter tz020
    on sz019 if gz019 do { az019, az020 } enter tz019
    on sz018 if gz018 do { az018, az020 } enter tz018
    on sz017 if gz017 do { az017, az020 } enter tz017
    on sz016 if gz016 do { az016, az020 } enter tz016
    on sz015 if gz015 do { az015, az020 } enter tz015
    on sz014 if gz014 do { az014, az020 } enter tz014
    on sz013 if gz013 do { az013, az020 } enter tz013
    on sz012 if gz012 do { az012, az020 } enter tz012
    on sz011 if gz011 do { az011, az020 } enter tz011
    on sz010 if gz010 do { az010, az020 } enter tz010
    on sz009 if gz009 do { az009, az020 } enter tz009
    on sz008 if gz008 do { az008, az020 } enter tz008
    on sz007 if gz007 do { az007, az020 } enter tz007
    on sz006 if gz006 do { az006, az020 } enter tz006
    on sz005 if gz005 do { az005, az020 } enter tz005
    on sz004 if gz004 do { az004, az020 } enter tz004
    on sz003 if gz003 do { az003, az020 } enter tz003
    on sz002 if gz002 do { az002, az020 } enter tz002
    on sz001 if gz001 do { az001, az020 } enter tz001
  }
  state tz019 {
    entry do { az019 }
    on sz033 enter cz019
    on sz032 if gz032 do { az032, az019 } enter tz032
    on sz031 if gz031 do { az031, az019 } enter tz031
    on sz030 if gz030 do { az030, az019 } enter tz030
    on sz029 if gz029 do { az029, az019 } enter tz029
    on sz028 if gz028 do { az028, az019 } enter tz028
    on sz027 if gz027 do { az027, az019 } enter tz027
    on sz026 if gz026 do { az026, az019 } enter tz026
    on sz025 if gz025 do { az025, az019 } enter tz025
    on sz024 if gz024 do { az024, az019 } enter tz024
    on sz023 if gz023 do { az023, az019 } enter tz023
    on sz022 if gz022 do { az022, az019 } enter tz022
    on sz021 if gz021 do { az021, az019 } enter tz021
    on sz020 if gz020 do { az020, az019 } enter tz020
    on sz019 if gz019 do { az019, az019 } enter tz019
    on sz018 if gz018 do { az018, az019 } enter tz018
    on sz017 if gz017 do { az017, az019 } enter tz017
    on sz016 if gz016 do { az016, az019 } enter tz016
    on sz015 if gz015 do { az015, az019 } enter tz015
    on sz014 if gz014 do { az014, az019 } enter tz014
    on sz013 if gz013 do { az013, az019 } enter tz013
    on sz012 if gz012 do { az012, az019 } enter tz012
    on sz011 if gz011 do { az011, az019 } enter tz011
    on sz010 if gz010 do { az010, az019 } enter tz010
    on sz009 if gz009 do { az009, az019 } enter tz009
    on sz008 if gz008 do { az008, az019 } enter tz008
    on sz007 if gz007 do { az007, az019 } enter tz007
    on sz006 if gz006 do { az006, az019 } enter tz006
    on sz005 if gz005 do { az005, az019 } enter tz005
    on sz004 if gz004 do { az004, az019 } enter tz004
    on sz003 if gz003 do { az003, az019 } enter tz003
    on sz002 if gz002 do { az002, az019 } enter tz002
    on sz001 if gz001 do { az001, az019 } enter tz001
  }
  state tz018 {
    entry do { az018 }
    on sz033 enter cz018
    on sz032 if gz032 do { az032, az018 } enter tz032
    on sz031 if gz031 do { az031, az018 } enter tz031
    on sz030 if gz030 do { az030, az018 } enter tz030
    on sz029 if gz029 do { az029, az018 } enter tz029
    on sz028 if gz028 do { az028, az018 } enter tz028
    on sz027 if gz027 do { az027, az018 } enter tz027
    on sz026 if gz026 do { az026, az018 } enter tz026
    on sz025 if gz025 do { az025, az018 } enter tz025
    on sz024 if gz024 do { az024, az018 } enter tz024
    on sz023 if gz023 do { az023, az018 } enter tz023
    on sz022 if gz022 do { az022, az018 } enter tz022
    on sz021 if gz021 do { az021, az018 } enter tz021
    on sz020 if gz020 do { az020, az018 } enter tz020
    on sz019 if gz019 do { az019, az018 } enter tz019
    on sz018 if gz018 do { az018, az018 } enter tz018
    on sz017 if gz017 do { az017, az018 } enter tz017
    on sz016 if gz016 do { az016, az018 } enter tz016
    on sz015 if gz015 do { az015, az018 } enter tz015
    on sz014 if gz014 do { az014, az018 } enter tz014
    on sz013 if gz013 do { az013, az018 } enter tz013
    on sz012 if gz012 do { az012, az018 } enter tz012
    on sz011 if gz011 do { az011, az018 } enter tz011
    on sz010 if gz010 do { az010, az018 } enter tz010
    on sz009 if gz009 do { az009, az018 } enter tz009
    on sz008 if gz008 do { az008, az018 } enter tz008
    on sz007 if gz007 do { az007, az018 } enter tz007
    on sz006 if gz006 do { az006, az018 } enter tz006
    on sz005 if gz005 do { az005, az018 } enter tz005
    on sz004 if gz004 do { az004, az018 } enter tz004
    on sz003 if gz003 do { az003, az018 } enter tz003
    on sz002 if gz002 do { az002, az018 } enter tz002
    on sz001 if gz001 do { az001, az018 } enter tz001
  }
  state tz017 {
    entry do { az017 }
    on sz033 enter cz017
    on sz032 if gz032 do { az032, az017 } enter tz032
    on sz031 if gz031 do { az031, az017 } enter tz031
    on sz030 if gz030 do { az030, az017 } enter tz030
    on sz029 if gz029 do { az029, az017 } enter tz029
    on sz028 if gz028 do { az028, az017 } enter tz028
    on sz027 if gz027 do { az027, az017 } enter tz027
    on sz026 if gz026 do { az026, az017 } enter tz026
    on sz025 if gz025 do { az025, az017 } enter tz025
    on sz024 if gz024 do { az024, az017 } enter tz024
    on sz023 if gz023 do { az023, az017 } enter tz023
    on sz022 if gz022 do { az022, az017 } enter tz022
    on sz021 if gz021 do { az021, az017 } enter tz021
    on sz020 if gz020 do { az020, az017 } enter tz020
    on sz019 if gz019 do { az019, az017 } enter tz019
    on sz018 if gz018 do { az018, az017 } enter tz018
    on sz017 if gz017 do { az017, az017 } enter tz017
    on sz016 if gz016 do { az016, az017 } enter tz016
    on sz015 if gz015 do { az015, az017 } enter tz015
    on sz014 if gz014 do { az014, az017 } enter tz014
    on sz013 if gz013 do { az013, az017 } enter tz013
    on sz012 if gz012 do { az012, az017 } enter tz012
    on sz011 if gz011 do { az011, az017 } enter tz011
    on sz010 if gz010 do { az010, az017 } enter tz010
    on sz009 if gz009 do { az009, az017 } enter tz009
    on sz008 if gz008 do { az008, az017 } enter tz008
    on sz007 if gz007 do { az007, az017 } enter tz007
    on sz006 if gz006 do { az006, az017 } enter tz006
    on sz005 if gz005 do { az005, az017 } enter tz005
    on sz004 if gz004 do { az004, az017 } enter tz004
    on sz003 if gz003 do { az003, az017 } enter tz003
    on sz002 if gz002 do { az002, az017 } enter tz002
    on sz001 if gz001 do { az001, az017 } enter tz001
  }
  state tz016 {
    entry do { az016 }
    on sz033 enter cz016
    on sz032 if gz032 do { az032, az016 } enter tz032
    on sz031 if gz031 do { az031, az016 } enter tz031
    on sz030 if gz030 do { az030, az016 } enter tz030
    on sz029 if gz029 do { az029, az016 } enter tz029
    on sz028 if gz028 do { az028, az016 } enter tz028
    on sz027 if gz027 do { az027, az016 } enter tz027
    on sz026 if gz026 do { az026, az016 } enter tz026
    on sz025 if gz025 do { az025, az016 } enter tz025
    on sz024 if gz024 do { az024, az016 } enter tz024
    on sz023 if gz023 do { az023, az016 } enter tz023
    on sz022 if gz022 do { az022, az016 } enter tz022
    on sz021 if gz021 do { az021, az016 } enter tz021
    on sz020 if gz020 do { az020, az016 } enter tz020
    on sz019 if gz019 do { az019, az016 } enter tz019
    on sz018 if gz018 do { az018, az016 } enter tz018
    on sz017 if gz017 do { az017, az016 } enter tz017
    on sz016 if gz016 do { az016, az016 } enter tz016
    on sz015 if gz015 do { az015, az016 } enter tz015
    on sz014 if gz014 do { az014, az016 } enter tz014
    on sz013 if gz013 do { az013, az016 } enter tz013
    on sz012 if gz012 do { az012, az016 } enter tz012
    on sz011 if gz011 do { az011, az016 } enter tz011
    on sz010 if gz010 do { az010, az016 } enter tz010
    on sz009 if gz009 do { az009, az016 } enter tz009
    on sz008 if gz008 do { az008, az016 } enter tz008
    on sz007 if gz007 do { az007, az016 } enter tz007
    on sz006 if gz006 do { az006, az016 } enter tz006
    on sz005 if gz005 do { az005, az016 } enter tz005
    on sz004 if gz004 do { az004, az016 } enter tz004
    on sz003 if gz003 do { az003, az016 } enter tz003
    on sz002 if gz002 do { az002, az016 } enter tz002
    on sz001 if gz001 do { az001, az016 } enter tz001
  }
  state tz015 {
    entry do { az015 }
    on sz033 enter cz015
    on sz032 if gz032 do { az032, az015 } enter tz032
    on sz031 if gz031 do { az031, az015 } enter tz031
    on sz030 if gz030 do { az030, az015 } enter tz030
    on sz029 if gz029 do { az029, az015 } enter tz029
    on sz028 if gz028 do { az028, az015 } enter tz028
    on sz027 if gz027 do { az027, az015 } enter tz027
    on sz026 if gz026 do { az026, az015 } enter tz026
    on sz025 if gz025 do { az025, az015 } enter tz025
    on sz024 if gz024 do { az024, az015 } enter tz024
    on sz023 if gz023 do { az023, az015 } enter tz023
    on sz022 if gz022 do { az022, az015 } enter tz022
    on sz021 if gz021 do { az021, az015 } enter tz021
    on sz020 if gz020 do { az020, az015 } enter tz020
    on sz019 if gz019 do { az019, az015 } enter tz019
    on sz018 if gz018 do { az018, az015 } enter tz018
    on sz017 if gz017 do { az017, az015 } enter tz017
    on sz016 if gz016 do { az016, az015 } enter tz016
    on sz015 if gz015 do { az015, az015 } enter tz015
    on sz014 if gz014 do { az014, az015 } enter tz014
    on sz013 if gz013 do { az013, az015 } enter tz013
    on sz012 if gz012 do { az012, az015 } enter tz012
    on sz011 if gz011 do { az011, az015 } enter tz011
    on sz010 if gz010 do { az010, az015 } enter tz010
    on sz009 if gz009 do { az009, az015 } enter tz009
    on sz008 if gz008 do { az008, az015 } enter tz008
    on sz007 if gz007 do { az007, az015 } enter tz007
    on sz006 if gz006 do { az006, az015 } enter tz006
    on sz005 if gz005 do { az005, az015 } enter tz005
    on sz004 if gz004 do { az004, az015 } enter tz004
    on sz003 if gz003 do { az003, az015 } enter tz003
    on sz002 if gz002 do { az002, az015 } enter tz002
    on sz001 if gz001 do { az001, az015 } enter tz001
  }
  state tz014 {
    entry do { az014 }
    on sz033 enter cz014
    on sz032 if gz032 do { az032, az014 } enter tz032
    on sz031 if gz031 do { az031, az014 } enter tz031
    on sz030 if gz030 do { az030, az014 } enter tz030
    on sz029 if gz029 do { az029, az014 } enter tz029
    on sz028 if gz028 do { az028, az014 } enter tz028
    on sz027 if gz027 do { az027, az014 } enter tz027
    on sz026 if gz026 do { az026, az014 } enter tz026
    on sz025 if gz025 do { az025, az014 } enter tz025
    on sz024 if gz024 do { az024, az014 } enter tz024
    on sz023 if gz023 do { az023, az014 } enter tz023
    on sz022 if gz022 do { az022, az014 } enter tz022
    on sz021 if gz021 do { az021, az014 } enter tz021
    on sz020 if gz020 do { az020, az014 } enter tz020
    on sz019 if gz019 do { az019, az014 } enter tz019
    on sz018 if gz018 do { az018, az014 } enter tz018
    on sz017 if gz017 do { az017, az014 } enter tz017
    on sz016 if gz016 do { az016, az014 } enter tz016
    on sz015 if gz015 do { az015, az014 } enter tz015
    on sz014 if gz014 do { az014, az014 } enter tz014
    on sz013 if gz013 do { az013, az014 } enter tz013
    on sz012 if gz012 do { az012, az014 } enter tz012
    on sz011 if gz011 do { az011, az014 } enter tz011
    on sz010 if gz010 do { az010, az014 } enter tz010
    on sz009 if gz009 do { az009, az014 } enter tz009
    on sz008 if gz008 do { az008, az014 } enter tz008
    on sz007 if gz007 do { az007, az014 } enter tz007
    on sz006 if gz006 do { az006, az014 } enter tz006
    on sz005 if gz005 do { az005, az014 } enter tz005
    on sz004 if gz004 do { az004, az014 } enter tz004
    on sz003 if gz003 do { az003, az014 } enter tz003
    on sz002 if gz002 do { az002, az014 } enter tz002
    on sz001 if gz001 do { az001, az014 } enter tz001
  }
  state tz013 {
    entry do { az013 }
    on sz033 enter cz013
    on sz032 if gz032 do { az032, az013 } enter tz032
    on sz031 if gz031 do { az031, az013 } enter tz031
    on sz030 if gz030 do { az030, az013 } enter tz030
    on sz029 if gz029 do { az029, az013 } enter tz029
    on sz028 if gz028 do { az028, az013 } enter tz028
    on sz027 if gz027 do { az027, az013 } enter tz027
    on sz026 if gz026 do { az026, az013 } enter tz026
    on sz025 if gz025 do { az025, az013 } enter tz025
    on sz024 if gz024 do { az024, az013 } enter tz024
    on sz023 if gz023 do { az023, az013 } enter tz023
    on sz022 if gz022 do { az022, az013 } enter tz022
    on sz021 if gz021 do { az021, az013 } enter tz021
    on sz020 if gz020 do { az020, az013 } enter tz020
    on sz019 if gz019 do { az019, az013 } enter tz019
    on sz018 if gz018 do { az018, az013 } enter tz018
    on sz017 if gz017 do { az017, az013 } enter tz017
    on sz016 if gz016 do { az016, az013 } enter tz016
    on sz015 if gz015 do { az015, az013 } enter tz015
    on sz014 if gz014 do { az014, az013 } enter tz014
    on sz013 if gz013 do { az013, az013 } enter tz013
    on sz012 if gz012 do { az012, az013 } enter tz012
    on sz011 if gz011 do { az011, az013 } enter tz011
    on sz010 if gz010 do { az010, az013 } enter tz010
    on sz009 if gz009 do { az009, az013 } enter tz009
    on sz008 if gz008 do { az008, az013 } enter tz008
    on sz007 if gz007 do { az007, az013 } enter tz007
    on sz006 if gz006 do { az006, az013 } enter tz006
    on sz005 if gz005 do { az005, az013 } enter tz005
    on sz004 if gz004 do { az004, az013 } enter tz004
    on sz003 if gz003 do { az003, az013 } enter tz003
    on sz002 if gz002 do { az002, az013 } enter tz002
    on sz001 if gz001 do { az001, az013 } enter tz001
  }
  state tz012 {
    entry do { az012 }
    on sz033 enter cz012
    on sz032 if gz032 do { az032, az012 } enter tz032
    on sz031 if gz031 do { az031, az012 } enter tz031
    on sz030 if gz030 do { az030, az012 } enter tz030
    on sz029 if gz029 do { az029, az012 } enter tz029
    on sz028 if gz028 do { az028, az012 } enter tz028
    on sz027 if gz027 do { az027, az012 } enter tz027
    on sz026 if gz026 do { az026, az012 } enter tz026
    on sz025 if gz025 do { az025, az012 } enter tz025
    on sz024 if gz024 do { az024, az012 } enter tz024
    on sz023 if gz023 do { az023, az012 } enter tz023
    on sz022 if gz022 do { az022, az012 } enter tz022
    on sz021 if gz021 do { az021, az012 } enter tz021
    on sz020 if gz020 do { az020, az012 } enter tz020
    on sz019 if gz019 do { az019, az012 } enter tz019
    on sz018 if gz018 do { az018, az012 } enter tz018
    on sz017 if gz017 do { az017, az012 } enter tz017
    on sz016 if gz016 do { az016, az012 } enter tz016
    on sz015 if gz015 do { az015, az012 } enter tz015
    on sz014 if gz014 do { az014, az012 } enter tz014
    on sz013 if gz013 do { az013, az012 } enter tz013
    on sz012 if gz012 do { az012, az012 } enter tz012
    on sz011 if gz011 do { az011, az012 } enter tz011
    on sz010 if gz010 do { az010, az012 } enter tz010
    on sz009 if gz009 do { az009, az012 } enter tz009
    on sz008 if gz008 do { az008, az012 } enter tz008
    on sz007 if gz007 do { az007, az012 } enter tz007
    on sz006 if gz006 do { az006, az012 } enter tz006
    on sz005 if gz005 do { az005, az012 } enter tz005
    on sz004 if gz004 do { az004, az012 } enter tz004
    on sz003 if gz003 do { az003, az012 } enter tz003
    on sz002 if gz002 do { az002, az012 } enter tz002
    on sz001 if gz001 do { az001, az012 } enter tz001
  }
  state tz011 {
    entry do { az011 }
    on sz033 enter cz011
    on sz032 if gz032 do { az032, az011 } enter tz032
    on sz031 if gz031 do { az031, az011 } enter tz031
    on sz030 if gz030 do { az030, az011 } enter tz030
    on sz029 if gz029 do { az029, az011 } enter tz029
    on sz028 if gz028 do { az028, az011 } enter tz028
    on sz027 if gz027 do { az027, az011 } enter tz027
    on sz026 if gz026 do { az026, az011 } enter tz026
    on sz025 if gz025 do { az025, az011 } enter tz025
    on sz024 if gz024 do { az024, az011 } enter tz024
    on sz023 if gz023 do { az023, az011 } enter tz023
    on sz022 if gz022 do { az022, az011 } enter tz022
    on sz021 if gz021 do { az021, az011 } enter tz021
    on sz020 if gz020 do { az020, az011 } enter tz020
    on sz019 if gz019 do { az019, az011 } enter tz019
    on sz018 if gz018 do { az018, az011 } enter tz018
    on sz017 if gz017 do { az017, az011 } enter tz017
    on sz016 if gz016 do { az016, az011 } enter tz016
    on sz015 if gz015 do { az015, az011 } enter tz015
    on sz014 if gz014 do { az014, az011 } enter tz014
    on sz013 if gz013 do { az013, az011 } enter tz013
    on sz012 if gz012 do { az012, az011 } enter tz012
    on sz011 if gz011 do { az011, az011 } enter tz011
    on sz010 if gz010 do { az010, az011 } enter tz010
    on sz009 if gz009 do { az009, az011 } enter tz009
    on sz008 if gz008 do { az008, az011 } enter tz008
    on sz007 if gz007 do { az007, az011 } enter tz007
    on sz006 if gz006 do { az006, az011 } enter tz006
    on sz005 if gz005 do { az005, az011 } enter tz005
    on sz004 if gz004 do { az004, az011 } enter tz004
    on sz003 if gz003 do { az003, az011 } enter tz003
    on sz002 if gz002 do { az002, az011 } enter tz002
    on sz001 if gz001 do { az001, az011 } enter tz001
  }
  state tz010 {
    entry do { az010 }
    on sz033 enter cz010
    on sz032 if gz032 do { az032, az010 } enter tz032
    on sz031 if gz031 do { az031, az010 } enter tz031
    on sz030 if gz030 do { az030, az010 } enter tz030
    on sz029 if gz029 do { az029, az010 } enter tz029
    on sz028 if gz028 do { az028, az010 } enter tz028
    on sz027 if gz027 do { az027, az010 } enter tz027
    on sz026 if gz026 do { az026, az010 } enter tz026
    on sz025 if gz025 do { az025, az010 } enter tz025
    on sz024 if gz024 do { az024, az010 } enter tz024
    on sz023 if gz023 do { az023, az010 } enter tz023
    on sz022 if gz022 do { az022, az010 } enter tz022
    on sz021 if gz021 do { az021, az010 } enter tz021
    on sz020 if gz020 do { az020, az010 } enter tz020
    on sz019 if gz019 do { az019, az010 } enter tz019
    on sz018 if gz018 do { az018, az010 } enter tz018
    on sz017 if gz017 do { az017, az010 } enter tz017
    on sz016 if gz016 do { az016, az010 } enter tz016
    on sz015 if gz015 do { az015, az010 } enter tz015
    on sz014 if gz014 do { az014, az010 } enter tz014
    on sz013 if gz013 do { az013, az010 } enter tz013
    on sz012 if gz012 do { az012, az010 } enter tz012
    on sz011 if gz011 do { az011, az010 } enter tz011
    on sz010 if gz010 do { az010, az010 } enter tz010
    on sz009 if gz009 do { az009, az010 } enter tz009
    on sz008 if gz008 do { az008, az010 } enter tz008
    on sz007 if gz007 do { az007, az010 } enter tz007
    on sz006 if gz006 do { az006, az010 } enter tz006
    on sz005 if gz005 do { az005, az010 } enter tz005
    on sz004 if gz004 do { az004, az010 } enter tz004
    on sz003 if gz003 do { az003, az010 } enter tz003
    on sz002 if gz002 do { az002, az010 } enter tz002
    on sz001 if gz001 do { az001, az010 } enter tz001
  }
  state tz009 {
    entry do { az009 }
    on sz033 enter cz009
    on sz032 if gz032 do { az032, az009 } enter tz032
    on sz031 if gz031 do { az031, az009 } enter tz031
    on sz030 if gz030 do { az030, az009 } enter tz030
    on sz029 if gz029 do { az029, az009 } enter tz029
    on sz028 if gz028 do { az028, az009 } enter tz028
    on sz027 if gz027 do { az027, az009 } enter tz027
    on sz026 if gz026 do { az026, az009 } enter tz026
    on sz025 if gz025 do { az025, az009 } enter tz025
    on sz024 if gz024 do { az024, az009 } enter tz024
    on sz023 if gz023 do { az023, az009 } enter tz023
    on sz022 if gz022 do { az022, az009 } enter tz022
    on sz021 if gz021 do { az021, az009 } enter tz021
    on sz020 if gz020 do { az020, az009 } enter tz020
    on sz019 if gz019 do { az019, az009 } enter tz019
    on sz018 if gz018 do { az018, az009 } enter tz018
    on sz017 if gz017 do { az017, az009 } enter tz017
    on sz016 if gz016 do { az016, az009 } enter tz016
    on sz015 if gz015 do { az015, az009 } enter tz015
    on sz014 if gz014 do { az014, az009 } enter tz014
    on sz013 if gz013 do { az013, az009 } enter tz013
    on sz012 if gz012 do { az012, az009 } enter tz012
    on sz011 if gz011 do { az011, az009 } enter tz011
    on sz010 if gz010 do { az010, az009 } enter tz010
    on sz009 if gz009 do { az009, az009 } enter tz009
    on sz008 if gz008 do { az008, az009 } enter tz008
    on sz007 if gz007 do { az007, az009 } enter tz007
    on sz006 if gz006 do { az006, az009 } enter tz006
    on sz005 if gz005 do { az005, az009 } enter tz005
    on sz004 if gz004 do { az004, az009 } enter tz004
    on sz003 if gz003 do { az003, az009 } enter tz003
    on sz002 if gz002 do { az002, az009 } enter tz002
    on sz001 if gz001 do { az001, az009 } enter tz001
  }
  state tz008 {
    entry do { az008 }
    on sz033 enter cz008
    on sz032 if gz032 do { az032, az008 } enter tz032
    on sz031 if gz031 do { az031, az008 } enter tz031
    on sz030 if gz030 do { az030, az008 } enter tz030
    on sz029 if gz029 do { az029, az008 } enter tz029
    on sz028 if gz028 do { az028, az008 } enter tz028
    on sz027 if gz027 do { az027, az008 } enter tz027
    on sz026 if gz026 do { az026, az008 } enter tz026
    on sz025 if gz025 do { az025, az008 } enter tz025
    on sz024 if gz024 do { az024, az008 } enter tz024
    on sz023 if gz023 do { az023, az008 } enter tz023
    on sz022 if gz022 do { az022, az008 } enter tz022
    on sz021 if gz021 do { az021, az008 } enter tz021
    on sz020 if gz020 do { az020, az008 } enter tz020
    on sz019 if gz019 do { az019, az008 } enter tz019
    on sz018 if gz018 do { az018, az008 } enter tz018
    on sz017 if gz017 do { az017, az008 } enter tz017
    on sz016 if gz016 do { az016, az008 } enter tz016
    on sz015 if gz015 do { az015, az008 } enter tz015
    on sz014 if gz014 do { az014, az008 } enter tz014
    on sz013 if gz013 do { az013, az008 } enter tz013
    on sz012 if gz012 do { az012, az008 } enter tz012
    on sz011 if gz011 do { az011, az008 } enter tz011
    on sz010 if gz010 do { az010, az008 } enter tz010
    on sz009 if gz009 do { az009, az008 } enter tz009
    on sz008 if gz008 do { az008, az008 } enter tz008
    on sz007 if gz007 do { az007, az008 } enter tz007
    on sz006 if gz006 do { az006, az008 } enter tz006
    on sz005 if gz005 do { az005, az008 } enter tz005
    on sz004 if gz004 do { az004, az008 } enter tz004
    on sz003 if gz003 do { az003, az008 } enter tz003
    on sz002 if gz002 do { az002, az008 } enter tz002
    on sz001 if gz001 do { az001, az008 } enter tz001
  }
  state tz007 {
    entry do { az007 }
    on sz033 enter cz007
    on sz032 if gz032 do { az032, az007 } enter tz032
    on sz031 if gz031 do { az031, az007 } enter tz031
    on sz030 if gz030 do { az030, az007 } enter tz030
    on sz029 if gz029 do { az029, az007 } enter tz029
    on sz028 if gz028 do { az028, az007 } enter tz028
    on sz027 if gz027 do { az027, az007 } enter tz027
    on sz026 if gz026 do { az026, az007 } enter tz026
    on sz025 if gz025 do { az025, az007 } enter tz025
    on sz024 if gz024 do { az024, az007 } enter tz024
    on sz023 if gz023 do { az023, az007 } enter tz023
    on sz022 if gz022 do { az022, az007 } enter tz022
    on sz021 if gz021 do { az021, az007 } enter tz021
    on sz020 if gz020 do { az020, az007 } enter tz020
    on sz019 if gz019 do { az019, az007 } enter tz019
    on sz018 if gz018 do { az018, az007 } enter tz018
    on sz017 if gz017 do { az017, az007 } enter tz017
    on sz016 if gz016 do { az016, az007 } enter tz016
    on sz015 if gz015 do { az015, az007 } enter tz015
    on sz014 if gz014 do { az014, az007 } enter tz014
    on sz013 if gz013 do { az013, az007 } enter tz013
    on sz012 if gz012 do { az012, az007 } enter tz012
    on sz011 if gz011 do { az011, az007 } enter tz011
    on sz010 if gz010 do { az010, az007 } enter tz010
    on sz009 if gz009 do { az009, az007 } enter tz009
    on sz008 if gz008 do { az008, az007 } enter tz008
    on sz007 if gz007 do { az007, az007 } enter tz007
    on sz006 if gz006 do { az006, az007 } enter tz006
    on sz005 if gz005 do { az005, az007 } enter tz005
    on sz004 if gz004 do { az004, az007 } enter tz004
    on sz003 if gz003 do { az003, az007 } enter tz003
    on sz002 if gz002 do { az002, az007 } enter tz002
    on sz001 if gz001 do { az001, az007 } enter tz001
  }
  state tz006 {
    entry do { az006 }
    on sz033 enter cz006
    on sz032 if gz032 do { az032, az006 } enter tz032
    on sz031 if gz031 do { az031, az006 } enter tz031
    on sz030 if gz030 do { az030, az006 } enter tz030
    on sz029 if gz029 do { az029, az006 } enter tz029
    on sz028 if gz028 do { az028, az006 } enter tz028
    on sz027 if gz027 do { az027, az006 } enter tz027
    on sz026 if gz026 do { az026, az006 } enter tz026
    on sz025 if gz025 do { az025, az006 } enter tz025
    on sz024 if gz024 do { az024, az006 } enter tz024
    on sz023 if gz023 do { az023, az006 } enter tz023
    on sz022 if gz022 do { az022, az006 } enter tz022
    on sz021 if gz021 do { az021, az006 } enter tz021
    on sz020 if gz020 do { az020, az006 } enter tz020
    on sz019 if gz019 do { az019, az006 } enter tz019
    on sz018 if gz018 do { az018, az006 } enter tz018
    on sz017 if gz017 do { az017, az006 } enter tz017
    on sz016 if gz016 do { az016, az006 } enter tz016
    on sz015 if gz015 do { az015, az006 } enter tz015
    on sz014 if gz014 do { az014, az006 } enter tz014
    on sz013 if gz013 do { az013, az006 } enter tz013
    on sz012 if gz012 do { az012, az006 } enter tz012
    on sz011 if gz011 do { az011, az006 } enter tz011
    on sz010 if gz010 do { az010, az006 } enter tz010
    on sz009 if gz009 do { az009, az006 } enter tz009
    on sz008 if gz008 do { az008, az006 } enter tz008
    on sz007 if gz007 do { az007, az006 } enter tz007
    on sz006 if gz006 do { az006, az006 } enter tz006
    on sz005 if gz005 do { az005, az006 } enter tz005
    on sz004 if gz004 do { az004, az006 } enter tz004
    on sz003 if gz003 do { az003, az006 } enter tz003
    on sz002 if gz002 do { az002, az006 } enter tz002
    on sz001 if gz001 do { az001, az006 } enter tz001
  }
  state tz005 {
    entry do { az005 }
    on sz033 enter cz005
    on sz032 if gz032 do { az032, az005 } enter tz032
    on sz031 if gz031 do { az031, az005 } enter tz031
    on sz030 if gz030 do { az030, az005 } enter tz030
    on sz029 if gz029 do { az029, az005 } enter tz029
    on sz028 if gz028 do { az028, az005 } enter tz028
    on sz027 if gz027 do { az027, az005 } enter tz027
    on sz026 if gz026 do { az026, az005 } enter tz026
    on sz025 if gz025 do { az025, az005 } enter tz025
    on sz024 if gz024 do { az024, az005 } enter tz024
    on sz023 if gz023 do { az023, az005 } enter tz023
    on sz022 if gz022 do { az022, az005 } enter tz022
    on sz021 if gz021 do { az021, az005 } enter tz021
    on sz020 if gz020 do { az020, az005 } enter tz020
    on sz019 if gz019 do { az019, az005 } enter tz019
    on sz018 if gz018 do { az018, az005 } enter tz018
    on sz017 if gz017 do { az017, az005 } enter tz017
    on sz016 if gz016 do { az016, az005 } enter tz016
    on sz015 if gz015 do { az015, az005 } enter tz015
    on sz014 if gz014 do { az014, az005 } enter tz014
    on sz013 if gz013 do { az013, az005 } enter tz013
    on sz012 if gz012 do { az012, az005 } enter tz012
    on sz011 if gz011 do { az011, az005 } enter tz011
    on sz010 if gz010 do { az010, az005 } enter tz010
    on sz009 if gz009 do { az009, az005 } enter tz009
    on sz008 if gz008 do { az008, az005 } enter tz008
    on sz007 if gz007 do { az007, az005 } enter tz007
    on sz006 if gz006 do { az006, az005 } enter tz006
    on sz005 if gz005 do { az005, az005 } enter tz005
    on sz004 if gz004 do { az004, az005 } enter tz004
    on sz003 if gz003 do { az003, az005 } enter tz003
    on sz002 if gz002 do { az002, az005 } enter tz002
    on sz001 if gz001 do { az001, az005 } enter tz001
  }
  state tz004 {
    entry do { az004 }
    on sz033 enter cz004
    on sz032 if gz032 do { az032, az004 } enter tz032
    on sz031 if gz031 do { az031, az004 } enter tz031
    on sz030 if gz030 do { az030, az004 } enter tz030
    on sz029 if gz029 do { az029, az004 } enter tz029
    on sz028 if gz028 do { az028, az004 } enter tz028
    on sz027 if gz027 do { az027, az004 } enter tz027
    on sz026 if gz026 do { az026, az004 } enter tz026
    on sz025 if gz025 do { az025, az004 } enter tz025
    on sz024 if gz024 do { az024, az004 } enter tz024
    on sz023 if gz023 do { az023, az004 } enter tz023
    on sz022 if gz022 do { az022, az004 } enter tz022
    on sz021 if gz021 do { az021, az004 } enter tz021
    on sz020 if gz020 do { az020, az004 } enter tz020
    on sz019 if gz019 do { az019, az004 } enter tz019
    on sz018 if gz018 do { az018, az004 } enter tz018
    on sz017 if gz017 do { az017, az004 } enter tz017
    on sz016 if gz016 do { az016, az004 } enter tz016
    on sz015 if gz015 do { az015, az004 } enter tz015
    on sz014 if gz014 do { az014, az004 } enter tz014
    on sz013 if gz013 do { az013, az004 } enter tz013
    on sz012 if gz012 do { az012, az004 } enter tz012
    on sz011 if gz011 do { az011, az004 } enter tz011
    on sz010 if gz010 do { az010, az004 } enter tz010
    on sz009 if gz009 do { az009, az004 } enter tz009
    on sz008 if gz008 do { az008, az004 } enter tz008
    on sz007 if gz007 do { az007, az004 } enter tz007
    on sz006 if gz006 do { az006, az004 } enter tz006
    on sz005 if gz005 do { az005, az004 } enter tz005
    on sz004 if gz004 do { az004, az004 } enter tz004
    on sz003 if gz003 do { az003, az004 } enter tz003
    on sz002 if gz002 do { az002, az004 } enter tz002
    on sz001 if gz001 do { az001, az004 } enter tz001
  }
  state tz003 {
    entry do { az003 }
    on sz033 enter cz003
    on sz032 if gz032 do { az032, az003 } enter tz032
    on sz031 if gz031 do { az031, az003 } enter tz031
    on sz030 if gz030 do { az030, az003 } enter tz030
    on sz029 if gz029 do { az029, az003 } enter tz029
    on sz028 if gz028 do { az028, az003 } enter tz028
    on sz027 if gz027 do { az027, az003 } enter tz027
    on sz026 if gz026 do { az026, az003 } enter tz026
    on sz025 if gz025 do { az025, az003 } enter tz025
    on sz024 if gz024 do { az024, az003 } enter tz024
    on sz023 if gz023 do { az023, az003 } enter tz023
    on sz022 if gz022 do { az022, az003 } enter tz022
    on sz021 if gz021 do { az021, az003 } enter tz021
    on sz020 if gz020 do { az020, az003 } enter tz020
    on sz019 if gz019 do { az019, az003 } enter tz019
    on sz018 if gz018 do { az018, az003 } enter tz018
    on sz017 if gz017 do { az017, az003 } enter tz017
    on sz016 if gz016 do { az016, az003 } enter tz016
    on sz015 if gz015 do { az015, az003 } enter tz015
    on sz014 if gz014 do { az014, az003 } enter tz014
    on sz013 if gz013 do { az013, az003 } enter tz013
    on sz012 if gz012 do { az012, az003 } enter tz012
    on sz011 if gz011 do { az011, az003 } enter tz011
    on sz010 if gz010 do { az010, az003 } enter tz010
    on sz009 if gz009 do { az009, az003 } enter tz009
    on sz008 if gz008 do { az008, az003 } enter tz008
    on sz007 if gz007 do { az007, az003 } enter tz007
    on sz006 if gz006 do { az006, az003 } enter tz006
    on sz005 if gz005 do { az005, az003 } enter tz005
    on sz004 if gz004 do { az004, az003 } enter tz004
    on sz003 if gz003 do { az003, az003 } enter tz003
    on sz002 if gz002 do { az002, az003 } enter tz002
    on sz001 if gz001 do { az001, az003 } enter tz001
  }
  state tz002 {
    entry do { az002 }
    on sz033 enter cz002
    on sz032 if gz032 do { az032, az002 } enter tz032
    on sz031 if gz031 do { az031, az002 } enter tz031
    on sz030 if gz030 do { az030, az002 } enter tz030
    on sz029 if gz029 do { az029, az002 } enter tz029
    on sz028 if gz028 do { az028, az002 } enter tz028
    on sz027 if gz027 do { az027, az002 } enter tz027
    on sz026 if gz026 do { az026, az002 } enter tz026
    on sz025 if gz025 do { az025, az002 } enter tz025
    on sz024 if gz024 do { az024, az002 } enter tz024
    on sz023 if gz023 do { az023, az002 } enter tz023
    on sz022 if gz022 do { az022, az002 } enter tz022
    on sz021 if gz021 do { az021, az002 } enter tz021
    on sz020 if gz020 do { az020, az002 } enter tz020
    on sz019 if gz019 do { az019, az002 } enter tz019
    on sz018 if gz018 do { az018, az002 } enter tz018
    on sz017 if gz017 do { az017, az002 } enter tz017
    on sz016 if gz016 do { az016, az002 } enter tz016
    on sz015 if gz015 do { az015, az002 } enter tz015
    on sz014 if gz014 do { az014, az002 } enter tz014
    on sz013 if gz013 do { az013, az002 } enter tz013
    on sz012 if gz012 do { az012, az002 } enter tz012
    on sz011 if gz011 do { az011, az002 } enter tz011
    on sz010 if gz010 do { az010, az002 } enter tz010
    on sz009 if gz009 do { az009, az002 } enter tz009
    on sz008 if gz008 do { az008, az002 } enter tz008
    on sz007 if gz007 do { az007, az002 } enter tz007
    on sz006 if gz006 do { az006, az002 } enter tz006
    on sz005 if gz005 do { az005, az002 } enter tz005
    on sz004 if gz004 do { az004, az002 } enter tz004
    on sz003 if gz003 do { az003, az002 } enter tz003
    on sz002 if gz002 do { az002, az002 } enter tz002
    on sz001 if gz001 do { az001, az002 } enter tz001
  }
  state tz001 {
    entry do { az001 }
    on sz033 enter cz001
    on sz032 if gz032 do { az032, az001 } enter tz032
    on sz031 if gz031 do { az031, az001 } enter tz031
    on sz030 if gz030 do { az030, az001 } enter tz030
    on sz029 if gz029 do { az029, az001 } enter tz029
    on sz028 if gz028 do { az028, az001 } enter tz028
    on sz027 if gz027 do { az027, az001 } enter tz027
    on sz026 if gz026 do { az026, az001 } enter tz026
    on sz025 if gz025 do { az025, az001 } enter tz025
    on sz024 if gz024 do { az024, az001 } enter tz024
    on sz023 if gz023 do { az023, az001 } enter tz023
    on sz022 if gz022 do { az022, az001 } enter tz022
    on sz021 if gz021 do { az021, az001 } enter tz021
    on sz020 if gz020 do { az020, az001 } enter tz020
    on sz019 if gz019 do { az019, az001 } enter tz019
    on sz018 if gz018 do { az018, az001 } enter tz018
    on sz017 if gz017 do { az017, az001 } enter tz017
    on sz016 if gz016 do { az016, az001 } enter tz016
    on sz015 if gz015 do { az015, az001 } enter tz015
    on sz014 if gz014 do { az014, az001 } enter tz014
    on sz013 if gz013 do { az013, az001 } enter tz013
    on sz012 if gz012 do { az012, az001 } enter tz012
    on sz011 if gz011 do { az011, az001 } enter tz011
    on sz010 if gz010 do { az010, az001 } enter tz010
    on sz009 if gz009 do { az009, az001 } enter tz009
    on sz008 if gz008 do { az008, az001 } enter tz008
    on sz007 if gz007 do { az007, az001 } enter tz007
    on sz006 if gz006 do { az006, az001 } enter tz006
    on sz005 if gz005 do { az005, az001 } enter tz005
    on sz004 if gz004 do { az004, az001 } enter tz004
    on sz003 if gz003 do { az003, az001 } enter tz003
    on sz002 if gz002 do { az002, az001 } enter tz002
    on sz001 if gz001 do { az001, az001 } enter tz001
  }
}
active component C {
  state machine instance mz033: M
  state machine instance mz032: M
  state machine instance mz031: M
  state machine instance mz030: M
  state machine instance mz029: M
  state machine instance mz028: M
}
instance c: C base id 0x100 queue size 10 stack size 100 priority 1
