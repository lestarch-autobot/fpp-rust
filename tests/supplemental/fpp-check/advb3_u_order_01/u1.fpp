port P
passive component Cp {
 output port o: [2] P
 sync input port i: P
}
instance c0: Cp base id 0
topology A {
 instance c0
}
instance c1: Cp base id 16
topology B {
 instance c1
}
instance c2: Cp base id 32
topology C {
 instance c2
}
instance c3: Cp base id 48
topology D {
 instance c3
}
instance c4: Cp base id 64
topology E {
 instance c4
}
instance c5: Cp base id 80
topology F {
 instance c5
}
instance c6: Cp base id 96
topology G {
 instance c6
}
instance c7: Cp base id 112
topology H {
 instance c7
}
instance c8: Cp base id 128
topology I {
 instance c8
}
instance c9: Cp base id 144
topology J {
 instance c9
}
instance c10: Cp base id 160
topology K {
 instance c10
}
instance c11: Cp base id 176
topology L {
 instance c11
}
