module R2 {
passive component C { command recv port a
 command reg port b
 command resp port c
 sync command X opcode 1
 sync command Y opcode 1 }
}
