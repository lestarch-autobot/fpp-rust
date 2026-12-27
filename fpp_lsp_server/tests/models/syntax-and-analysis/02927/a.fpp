module R0 {
passive component C { sync input port p: CP }
port CP
instance i: C base id -1
}
module R3 {
port P -> NoSuch
}
