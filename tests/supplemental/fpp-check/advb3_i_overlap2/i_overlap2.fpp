passive component S {
  telemetry port tlmOut
  time get port timeGetOut
  telemetry T: U8 id 10
}
instance s2: S base id 0x10A
instance s1: S base id 0x100
