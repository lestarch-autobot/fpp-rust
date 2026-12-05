@ ann 1 []
dictionary constant c1 = "ab" @< post []
@ ann 2 []
dictionary constant c2 = "ab" @< post []
@ ann 3 []
dictionary constant c3 = "ab" @< post []
@ ann 4 []
dictionary constant c4 = "ab" @< post []
@ ann 5 []
dictionary constant c5 = "ab" @< post []
@ ann 6 []
dictionary constant c6 = "ab" @< post []
@ ann 7 []
dictionary constant c7 = "ab" @< post []
@ ann 8 []
dictionary constant c8 = "ab" @< post []
@ ann 9 [	]
dictionary constant c9 = "a	b" @< post [	]
@ ann b []
dictionary constant cb = "ab" @< post []
@ ann c []
dictionary constant cc = "ab" @< post []
@ ann e []
dictionary constant ce = "ab" @< post []
@ ann f []
dictionary constant cf = "ab" @< post []
@ ann 10 []
dictionary constant c10 = "ab" @< post []
@ ann 11 []
dictionary constant c11 = "ab" @< post []
@ ann 12 []
dictionary constant c12 = "ab" @< post []
@ ann 13 []
dictionary constant c13 = "ab" @< post []
@ ann 14 []
dictionary constant c14 = "ab" @< post []
@ ann 15 []
dictionary constant c15 = "ab" @< post []
@ ann 16 []
dictionary constant c16 = "ab" @< post []
@ ann 17 []
dictionary constant c17 = "ab" @< post []
@ ann 18 []
dictionary constant c18 = "ab" @< post []
@ ann 19 []
dictionary constant c19 = "ab" @< post []
@ ann 1b []
dictionary constant c1b = "ab" @< post []
@ ann 1c []
dictionary constant c1c = "ab" @< post []
@ ann 1d []
dictionary constant c1d = "ab" @< post []
@ ann 1e []
dictionary constant c1e = "ab" @< post []
@ ann 1f []
dictionary constant c1f = "ab" @< post []
@ ann 7f []
dictionary constant c7f = "ab" @< post []
@ ann 80 []
dictionary constant c80 = "ab" @< post []
@ ann 85 []
dictionary constant c85 = "ab" @< post []
@ ann 9f []
dictionary constant c9f = "ab" @< post []
@ ann a0 [ ]
dictionary constant ca0 = "a b" @< post [ ]
@ ann ad [­]
dictionary constant cad = "a­b" @< post [­]
@ ann 2028 [ ]
dictionary constant c2028 = "a b" @< post [ ]
@ ann 2029 [ ]
dictionary constant c2029 = "a b" @< post [ ]
@ ann feff [﻿]
dictionary constant cfeff = "a﻿b" @< post [﻿]
@ ann fffd [�]
dictionary constant cfffd = "a�b" @< post [�]
@ ann ffff [￿]
dictionary constant cffff = "a￿b" @< post [￿]
@ ann d7ff [퟿]
dictionary constant cd7ff = "a퟿b" @< post [퟿]
@ ann e000 []
dictionary constant ce000 = "ab" @< post []
@ ann 10000 [𐀀]
dictionary constant c10000 = "a𐀀b" @< post [𐀀]
@ ann 1f600 [😀]
dictionary constant c1f600 = "a😀b" @< post [😀]
@ ann 10ffff [􏿿]
dictionary constant c10ffff = "a􏿿b" @< post [􏿿]
@ ann 200b [​]
dictionary constant c200b = "a​b" @< post [​]
@ ann 202e [‮]
dictionary constant c202e = "a‮b" @< post [‮]
dictionary constant ml = """
  line1 \" \\ \q
	line2
    line3
  """
active component C {
  include "comp_ports.inc"
  event E(a: U8) severity fatal format "[ ] {}"
  telemetry t: U8 format "{}"
  product record r: U8
  product container k
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
