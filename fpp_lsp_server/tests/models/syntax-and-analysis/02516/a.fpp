module R0 {
topology T { import T }
}
module R1 {
passive component C { param get port a
 param set port b
 param P: U32 default "s" }
}
module R2 {
constant é = 1
}
