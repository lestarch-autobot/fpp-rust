module A { module B {
  passive component C { 
    telemetry port tlmOut
    time get port timeGetOut
    telemetry X: A.B.E }
  enum E { V }
  instance c: C base id 1
  topology Sub { instance c }
  deployment topology D1 { import Sub }
  module Z { deployment topology D3 { instance A.B.c } }
} 
deployment topology D2 { instance B.c }
system Sys1: B.Z.D3 }
topology NotDeployment { instance A.B.c }
