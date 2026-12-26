module R0 {
passive component C { telemetry t: U32 }
}
module R1 {
interface I { import I }
}
module R2 {
array Q = [] U32
}
