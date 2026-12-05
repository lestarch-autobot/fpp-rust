port P
passive component Cp {
 output port o: [2] P
 sync input port i: P
}
instance c0: Cp base id 0
topology Zeta {
 instance c0
}
instance c1: Cp base id 16
topology alpha {
 instance c1
}
instance c2: Cp base id 32
topology Mid {
 instance c2
}
instance c3: Cp base id 48
topology T1 {
 instance c3
}
instance c4: Cp base id 64
topology T2 {
 instance c4
}
instance c5: Cp base id 80
topology Beta {
 instance c5
}
instance c6: Cp base id 96
topology Q {
 instance c6
}
instance c7: Cp base id 112
topology Top9 {
 instance c7
}
