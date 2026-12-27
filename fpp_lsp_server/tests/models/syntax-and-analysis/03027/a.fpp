struct S_0 { a_0: [0] U32 }
module R1 {
state machine M { initial enter S
 state S { on s enter T } }
}
module R2 {
state machine Q { initial enter }
}
passive component C_3 { sync input port p_3: CP_3
 output port o_3: CP_3 }
port CP_3
instance i_3: C_3 base id 1
instance i_3: C_3 base id 2
