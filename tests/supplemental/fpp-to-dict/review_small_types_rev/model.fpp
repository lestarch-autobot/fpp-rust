module M {
  passive component C {
    telemetry port tlmOut
    time get port timeGetOut
    telemetry Ch2: T
    telemetry Ch1: S
  }
  instance c: C base id 0x100
  deployment topology Top { instance c }
  type T = A
  struct S { b: U32, a: Z } 
  enum A { X, Y }
  array Z = [3] U32
}
