port P
passive component Cp {
 output port o: [2] P
 sync input port i: P
}
module M0 { instance c0: Cp base id 0 }
module M1 { instance c1: Cp base id 16 }
module M2 { instance c2: Cp base id 32 }
module M0 { instance c3: Cp base id 48 }
module M1 { instance c4: Cp base id 64 }
module M2 { instance c5: Cp base id 80 }
module M0 { instance c6: Cp base id 96 }
module M1 { instance c7: Cp base id 112 }
module M2 { instance c8: Cp base id 128 }
module M0 { instance c9: Cp base id 144 }
module M1 { instance c10: Cp base id 160 }
module M2 { instance c11: Cp base id 176 }
module M0 { instance c12: Cp base id 192 }
module M1 { instance c13: Cp base id 208 }
module M2 { instance c14: Cp base id 224 }
module M0 { instance c15: Cp base id 240 }
module M1 { instance c16: Cp base id 256 }
module M2 { instance c17: Cp base id 272 }
module M0 { instance c18: Cp base id 288 }
module M1 { instance c19: Cp base id 304 }
module M2 { instance c20: Cp base id 320 }
module M0 { instance c21: Cp base id 336 }
module M1 { instance c22: Cp base id 352 }
module M2 { instance c23: Cp base id 368 }
module M0 { instance c24: Cp base id 384 }
module M1 { instance c25: Cp base id 400 }
module M2 { instance c26: Cp base id 416 }
module M0 { instance c27: Cp base id 432 }
module M1 { instance c28: Cp base id 448 }
module M2 { instance c29: Cp base id 464 }
topology T {
 instance M0.c0
 instance M1.c1
 instance M2.c2
 instance M0.c3
 instance M1.c4
 instance M2.c5
 instance M0.c6
 instance M1.c7
 instance M2.c8
 instance M0.c9
 instance M1.c10
 instance M2.c11
 instance M0.c12
 instance M1.c13
 instance M2.c14
 instance M0.c15
 instance M1.c16
 instance M2.c17
 instance M0.c18
 instance M1.c19
 instance M2.c20
 instance M0.c21
 instance M1.c22
 instance M2.c23
 instance M0.c24
 instance M1.c25
 instance M2.c26
 instance M0.c27
 instance M1.c28
 instance M2.c29
}
