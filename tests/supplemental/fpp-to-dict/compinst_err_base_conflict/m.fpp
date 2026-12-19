passive component B {
  sync input port pIn: Ports.P
  telemetry port tlmOut
  time get port timeGetOut
  telemetry T: U32
}
instance x: B base id 0x100
instance y: B base id 0x100
deployment topology D {
  instance x
  instance y
}
