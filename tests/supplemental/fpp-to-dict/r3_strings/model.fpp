dictionary constant s1 = "del c1 nbsp  ls  ps  bom﻿ astral😀 nul? tab	 esc bell bs ff vt us"
dictionary constant s2 = "quote\" backslash\\ slash/ \q \n \t \u0041 \\u0041 \/"
dictionary constant s3 = """
  multi
    line "quoted" \"esc\"
  end\\
  """
dictionary constant s4 = ""
dictionary constant s5 = "<>&' {} %d %s {x} {{}}"
dictionary constant s6 = """"""
dictionary constant s7 = """ a "" b """
@ ann with "quotes" \ backslash 	tab
@
@   leading spaces and trailing   
@ émoji 😀 ‮rtl‬ 
dictionary constant s8 = 1 @< post "x" \
@< orphan post
array A = [2] string size 3 default [ "é😀", "\"\\" ] format "v={} \"q\" é"
struct S { @ pre
  m: string format "<{}>" @< post
} default { m = "d\"q" }
@ e pre
enum E { @ c pre
  A @< c post
  B
} @< e post
active component C {
  include "comp_ports.inc"
  @ cmd ann "q"
  async command K(@ p ann
    a: string size 10 @< p post
    b: U8) @< cmd post
  event Ev(a: string) severity warning high format "x {} \"q\" \\ é😀 {{}} %" @< ev post
  event Ev2 severity diagnostic format ""
  event Ev3 severity command format """
    multi
    """ throttle 1
  telemetry t: A format "{} é\"" @< t
  telemetry t2: S
  telemetry t3: E
  param p: string default "é\"\\"
  param p2: string size 2 default ""
  product record r: U8
  product container k
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
@ top ann
deployment topology T { instance c } @< top post
