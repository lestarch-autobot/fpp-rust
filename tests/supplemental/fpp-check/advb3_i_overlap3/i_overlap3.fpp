passive component S {
  telemetry port tlmOut
  time get port timeGetOut
  telemetry T: U8 id 10
}
passive component E { }
instance s1: S base id 0x100
instance e1: E base id 0x105
instance e2: E base id 0x105
instance s3: S base id 0x10B
