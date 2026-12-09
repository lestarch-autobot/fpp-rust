@ The severity levels and the update setting that no reference test parses
passive component C {

  event Command(a: U32) severity command id 0x00 format "{}"

  event Diagnostic(a: U32) severity diagnostic id 0x01 format "{}" throttle 10

  event Fatal(a: U32) severity fatal format "{}"

  telemetry T: U32 id 0x00 update always format "{}" low { red 0, orange 1 } high { yellow 2 }

}

@ A default value of a struct
struct S {
  x: U32
  y: string format "{}"
} default { x = 1, y = "abc" }

@ A topology that implements interfaces
topology T implements I, M.J {

}
