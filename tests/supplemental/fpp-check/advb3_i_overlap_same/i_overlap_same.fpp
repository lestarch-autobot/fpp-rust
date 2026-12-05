passive component E { }
passive component S {
  telemetry port tlmOut
  time get port timeGetOut
  telemetry T: U8
}
instance e1: E base id 0
instance s1: S base id 0
instance e2: E base id 0
