module M {
  array Z = [3] U32
  enum A { X, Y }
  struct S { b: U32, a: Z } 
  type T = A
  passive component C {
    telemetry port tlmOut
    time get port timeGetOut
    telemetry Ch1: S
    telemetry Ch2: T
  }
  instance c: C base id 0x100
  deployment topology Top { instance c }
}
