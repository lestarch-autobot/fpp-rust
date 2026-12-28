module M {
  state machine S { initial enter A
    state A }
  port P
  passive component C { sync input port p: P
    output port o: P
    output port q: P
    include "inc.fppi"
    telemetry port tlmOut
    time get port timeGetOut
    telemetry T1: U32 }
  instance c: C base id 0x100
  instance d: C base id 0x200
  topology T { instance c
    instance d
    connections g { c.o -> d.p } }
}
